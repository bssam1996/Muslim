import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/constants.dart';
import '../../utils/api_utils.dart';
import '../../utils/helper.dart';
import '../../utils/prayer_alert_options.dart';
import '../../utils/web_prayer_push.dart';
import '../settings/settings.dart';

class WebPrayerNotifications extends StatefulWidget {
  const WebPrayerNotifications({super.key, required this.preferences});

  final Future<SharedPreferences> preferences;

  @override
  State<WebPrayerNotifications> createState() => _WebPrayerNotificationsState();
}

class _WebPrayerNotificationsState extends State<WebPrayerNotifications> {
  SharedPreferences? _prefs;
  Map<String, int?> _prayers = {};
  Map<String, int?> _saved = {};
  Map<String, dynamic>? _status;
  String? _publicKey;
  String? _location;
  String? _feedback;
  bool _busy = true;

  WebPrayerPush get _service => webPrayerPush;
  bool get _active => _status != null;
  bool get _canEnable =>
      _publicKey != null &&
      _location != null &&
      _service.browser.permission != 'denied' &&
      _prayers.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await widget.preferences;
      final location = await getSavedLocation();
      final choices = _service.choices(prefs);
      if (!mounted) return;
      _prefs = prefs;
      _location = location['error'] == '' ? getAddressLocation(location) : null;
      _prayers = Map.of(choices);
      _saved = choices;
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
            child: DropdownButtonFormField<int>(
              key: ValueKey(name),
              initialValue: minutes,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Prayer_Reminder_Minutes'.tr(),
              ),
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option,
                    child: Text(
                      option == 0
                          ? 'Web_Notifications_No_Reminder'.tr()
                          : 'Prayer_Reminder_Minutes_Before'.tr(
                              namedArgs: {'minutes': '$option'},
                            ),
                    ),
                  ),
              ],
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _prayers[name] = value == 0 ? null : value;
                    }),
            ),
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_busy) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              Text(_availability.tr()),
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
                    setState(() => _busy = true);
                    await _load();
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
                  child: Text(_feedback!.tr(), semanticsLabel: _feedback!.tr()),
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
                  if (supported && !_busy && _publicKey == null)
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _busy = true;
                          _feedback = null;
                        });
                        _load();
                      },
                      child: Text('Web_Notifications_Retry'.tr()),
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
    );
  }
}
