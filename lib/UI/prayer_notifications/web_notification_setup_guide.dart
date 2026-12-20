import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../../utils/web_push_browser_info.dart';

class WebNotificationSetupGuide extends StatelessWidget {
  const WebNotificationSetupGuide({
    super.key,
    required this.browser,
    required this.needsInstallation,
    required this.supported,
    required this.permission,
  });

  final WebPushBrowserInfo browser;
  final bool needsInstallation;
  final bool supported;
  final String permission;

  String get _browserName => switch (browser.kind) {
    WebPushBrowserKind.appleMobile => 'iPhone / iPad',
    WebPushBrowserKind.chrome => 'Chrome',
    WebPushBrowserKind.edge => 'Microsoft Edge',
    WebPushBrowserKind.firefox => 'Firefox',
    WebPushBrowserKind.safari => 'Safari',
    WebPushBrowserKind.samsungInternet => 'Samsung Internet',
    WebPushBrowserKind.opera => 'Opera',
    WebPushBrowserKind.other => 'Web_Notifications_Guide_Generic_Browser'.tr(),
  };

  String get _permissionStep => switch (browser.kind) {
    WebPushBrowserKind.appleMobile => 'Web_Notifications_Guide_iOS_Permission',
    WebPushBrowserKind.chrome => 'Web_Notifications_Guide_Chrome',
    WebPushBrowserKind.edge => 'Web_Notifications_Guide_Edge',
    WebPushBrowserKind.firefox => 'Web_Notifications_Guide_Firefox',
    WebPushBrowserKind.safari => 'Web_Notifications_Guide_Safari',
    WebPushBrowserKind.samsungInternet => 'Web_Notifications_Guide_Samsung',
    WebPushBrowserKind.opera => 'Web_Notifications_Guide_Opera',
    WebPushBrowserKind.other => 'Web_Notifications_Guide_Generic_Permission',
  };

  List<String> get _steps {
    if (needsInstallation) {
      return const [
        'Web_Notifications_Guide_iOS_Open',
        'Web_Notifications_Guide_iOS_Share',
        'Web_Notifications_Guide_iOS_Add',
        'Web_Notifications_Guide_iOS_Launch',
      ];
    }
    if (!supported) return const ['Web_Notifications_Guide_Unsupported'];
    final deviceStep = browser.android
        ? 'Web_Notifications_Guide_Android_Permission'
        : browser.kind == WebPushBrowserKind.safari
        ? 'Web_Notifications_Guide_Mac_Permission'
        : browser.kind == WebPushBrowserKind.chrome
        ? 'Web_Notifications_Guide_Chrome_Background'
        : null;
    if (permission == 'denied') {
      return [
        _permissionStep,
        if (deviceStep != null) deviceStep,
        'Web_Notifications_Guide_Refresh',
        'Web_Notifications_Guide_Enable',
      ];
    }
    return [
      'Web_Notifications_Guide_Enable',
      _permissionStep,
      if (deviceStep != null) deviceStep,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final name = _browserName;
    final args = {'browser': name};
    final steps = _steps;
    return Container(
      key: const ValueKey('web-notification-setup-guide'),
      padding: const EdgeInsets.all(AppSpacing.page),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.notifications_active_outlined, color: palette.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  container: true,
                  header: true,
                  child: Text(
                    'Web_Notifications_Guide_Title'.tr(namedArgs: args),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (index, step) in steps.indexed)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == steps.length - 1 ? 0 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accentSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: palette.scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(step.tr(namedArgs: args))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
