import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/app_dropdown.dart';
import '../../shared/app_theme.dart';
import '../../shared/festival_page_body.dart';
import '../../shared/constants.dart';
import '../../utils/api_utils.dart';
import '../../utils/helper.dart';
import '../../utils/prayer_alert_options.dart';
import '../../utils/web_prayer_push.dart';
import '../settings/settings.dart';
import 'web_notification_setup_guide.dart';

class WebPrayerNotifications extends StatefulWidget {
  const WebPrayerNotifications({super.key, required this.preferences});

  final Future<SharedPreferences> preferences;

  @override
  State<WebPrayerNotifications> createState() => _WebPrayerNotificationsState();
}

class _WebPrayerNotificationsState extends State<WebPrayerNotifications>
    with WidgetsBindingObserver {
  SharedPreferences? _prefs;
  Map<String, int?> _prayers = {};
  Map<String, int?> _saved = {};
  Map<String, dynamic>? _status;
  String? _publicKey;
  String? _location;
  String? _feedback;
  String? _observedPermission;
  bool _busy = true;

  WebPrayerPush get _service => webPrayerPush;
  bool get _active =>
      _status != null && _service.browser.permission == 'granted';
  bool get _canEnable =>
      _publicKey != null &&
      _location != null &&
      _service.browser.permission != 'denied' &&
      _prayers.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_busy &&
        _observedPermission != _service.browser.permission) {
      _refresh();
    }
  }

  void _refresh() {
    if (_busy) return;
    setState(() => _busy = true);
    _load(preserveChoices: true);
  }

  Future<void> _load({bool preserveChoices = false}) async {
    _publicKey = null;
    _status = null;
    _feedback = null;
    try {
      final prefs = await widget.preferences;
      final location = await getSavedLocation();
      final choices = _service.choices(prefs);
      if (!mounted) return;
      if (!preserveChoices || _prefs == null) {
        _prayers = Map.of(choices);
        _saved = choices;
      }
      _prefs = prefs;
      _location = location['error'] == '' ? getAddressLocation(location) : null;
      if (_service.browser.supported && !_service.browser.needsInstallation) {
        _publicKey = await _service.prepare();
        if (_service.token(prefs) != null) {
          final synced = await _service.sync(widget.preferences);
          if (synced) {
            _status = await _service.status(prefs);
          } else if (!_service.pendingRemoval(prefs)) {
            _feedback = 'Web_Notifications_Reconnect';
          }
        }
      }
    } catch (_) {
      _feedback = 'Web_Notifications_Unavailable';
    } finally {
      _observedPermission = _service.browser.permission;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _change(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      await action();
    } on WebPushRequestFailure catch (error) {
      _feedback = error.statusCode == 429
          ? 'Web_Notifications_Try_Again'
          : 'Web_Notifications_Save_Failed';
    } catch (_) {
      _feedback = _service.browser.permission == 'denied'
          ? 'Web_Notifications_Blocked'
          : 'Web_Notifications_Save_Failed';
    } finally {
      _observedPermission = _service.browser.permission;
      if (mounted) setState(() => _busy = false);
    }
  }

  void _enable() => _change(() async {
    _status = await _service.enable(_prefs!, _publicKey!, _prayers);
    _saved = Map.of(_prayers);
  });

  void _save() => _change(() async {
    _status = await _service.save(_prefs!, _prayers);
    _saved = Map.of(_prayers);
  });

  void _disable() => _change(() async {
    _status = null;
    await _service.disable(_prefs!);
  });

  void _test() => _change(() async {
    await _service.test(_prefs!);
    _feedback = 'Notifications_Test_Requested';
  });

  String get _availability {
    if (_service.browser.needsInstallation) return 'Web_Notifications_Install';
    if (!_service.browser.supported) {
      return 'Prayer_Notifications_Not_Supported';
    }
    if (_service.browser.permission == 'denied') {
      return 'Web_Notifications_Blocked';
    }
    if (_prefs != null && _service.pendingRemoval(_prefs!)) {
      return 'Web_Notifications_Removal_Pending';
    }
    if (_active) return 'Web_Notifications_Active';
    return 'Web_Notifications_Description';
  }

  Widget _prayerControls(String name) {
    final enabled = _prayers.containsKey(name);
    final minutes = _prayers[name] ?? 0;
    final options = {0, ...reminderMinutePresets, minutes}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(name.tr()),
          value: enabled,
          onChanged: _busy
              ? null
              : (value) => setState(() {
                  if (value) {
                    _prayers[name] = null;
                  } else {
                    _prayers.remove(name);
                  }
                }),
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: AppDropdown<int>(
              key: ValueKey(name),
              label: 'Prayer_Reminder_Minutes'.tr(),
              value: minutes,
              options: {
                for (final option in options)
                  option: option == 0
                      ? 'Web_Notifications_No_Reminder'.tr()
                      : 'Prayer_Reminder_Minutes_Before'.tr(
                          namedArgs: {'minutes': '$option'},
                        ),
              },
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _prayers[name] = value == 0 ? null : value;
                    }),
            ),
          ),
        if (enabled && PRAYER_NOTIFICATION_NAMES.contains(name))
          TextButton.icon(
            onPressed: _busy
                ? null
                : () => setState(() {
                    for (final prayer in PRAYER_NOTIFICATION_NAMES) {
                      _prayers[prayer] = _prayers[name];
                    }
                  }),
            icon: const Icon(Icons.copy_all_outlined),
            label: Text('Web_Prayer_Apply_All'.tr()),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final next = _status?['next_alert'] as Map<String, dynamic>?;
    final hasCredential = _prefs != null && _service.token(_prefs!) != null;
    final supported =
        _service.browser.supported && !_service.browser.needsInstallation;
    return Scaffold(
      appBar: AppBar(title: Text('Prayer_Notifications_Title'.tr())),
      body: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppPalette.of(context).webContentGradient,
        ),
        child: FestivalPageBody(
          safeArea: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_busy) const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(_availability.tr()),
                  if (!_busy &&
                      !_active &&
                      !(_prefs != null &&
                          _service.pendingRemoval(_prefs!))) ...[
                    const SizedBox(height: 14),
                    WebNotificationSetupGuide(
                      browser: _service.browser.info,
                      needsInstallation: _service.browser.needsInstallation,
                      supported: _service.browser.supported,
                      permission: _service.browser.permission,
                    ),
                  ],
                  if (supported && _location != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(_location!),
                      subtitle: Text('Settings_Location_Title'.tr()),
                    ),
                  if (supported && _location == null && !_busy)
                    TextButton.icon(
                      icon: const Icon(Icons.location_on_outlined),
                      label: Text('Settings_Location_Change'.tr()),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SettingsPageClass(prefs: widget.preferences),
                          ),
                        );
                        if (!mounted) return;
                        _refresh();
                      },
                    ),
                  if (_active)
                    Text(
                      next == null
                          ? 'Notifications_None_Scheduled'.tr()
                          : (next['reminder_minutes'] == null
                                    ? 'Notifications_Next_Scheduled'
                                    : 'Prayer_Reminder_Next_Scheduled')
                                .tr(
                                  namedArgs: {
                                    'prayer': (next['prayer'] as String).tr(),
                                    'date':
                                        DateFormat.yMMMd(
                                          context.locale.toLanguageTag(),
                                        ).format(
                                          DateTime.parse(
                                            next['local_date'] as String,
                                          ),
                                        ),
                                    'time': next['local_time'] as String,
                                  },
                                ),
                    ),
                  if (_feedback != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        _feedback!.tr(),
                        semanticsLabel: _feedback!.tr(),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (supported && !_active)
                        FilledButton(
                          onPressed: _busy || !_canEnable ? null : _enable,
                          child: Text('Web_Notifications_Enable'.tr()),
                        ),
                      if (supported && !_active)
                        OutlinedButton(
                          onPressed: _busy ? null : _refresh,
                          child: Text('Web_Notifications_Check_Again'.tr()),
                        ),
                      if (_active)
                        OutlinedButton(
                          onPressed: _busy ? null : _test,
                          child: Text('Notifications_Test'.tr()),
                        ),
                      if (hasCredential)
                        TextButton(
                          onPressed: _busy ? null : _disable,
                          child: Text('Web_Notifications_Disable'.tr()),
                        ),
                    ],
                  ),
                  if (supported && _publicKey != null && _location != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Prayer_Notifications_Prayers_Title'.tr(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    for (final name in PRAYER_NAMES) _prayerControls(name),
                    if (_active)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: FilledButton(
                          onPressed: _busy || mapEquals(_prayers, _saved)
                              ? null
                              : _save,
                          child: Text('Web_Notifications_Save'.tr()),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
