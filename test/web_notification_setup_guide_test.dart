import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/UI/prayer_notifications/web_notification_setup_guide.dart';
import 'package:muslim/utils/web_push_browser_info.dart';

import 'support/daily_use_test_host.dart';

void main() {
  initializeDailyUseTests();

  test('detects browser variants without confusing Chromium with Chrome', () {
    for (final (agent, platform, touches, expected, android) in [
      (
        'Mozilla/5.0 Chrome/131.0 Safari/537.36 Edg/131.0',
        'Win32',
        0,
        WebPushBrowserKind.edge,
        false,
      ),
      (
        'Mozilla/5.0 (Android 14) Chrome/131.0 SamsungBrowser/27.0 Safari/537.36',
        'Linux',
        5,
        WebPushBrowserKind.samsungInternet,
        true,
      ),
      (
        'Mozilla/5.0 Chrome/131.0 Safari/537.36 OPR/116.0',
        'Win32',
        0,
        WebPushBrowserKind.opera,
        false,
      ),
      (
        'Mozilla/5.0 Chrome/131.0 Safari/537.36',
        'Win32',
        0,
        WebPushBrowserKind.chrome,
        false,
      ),
      (
        'Mozilla/5.0 Firefox/134.0',
        'Linux',
        0,
        WebPushBrowserKind.firefox,
        false,
      ),
      (
        'Mozilla/5.0 Version/18.3 Safari/605.1.15',
        'MacIntel',
        0,
        WebPushBrowserKind.safari,
        false,
      ),
      (
        'Mozilla/5.0 Version/18.3 Safari/605.1.15',
        'MacIntel',
        5,
        WebPushBrowserKind.appleMobile,
        false,
      ),
      (
        'Mozilla/5.0 (iPhone) CriOS/131.0 Mobile Safari/604.1',
        'iPhone',
        5,
        WebPushBrowserKind.appleMobile,
        false,
      ),
      (
        'Mozilla/5.0 OtherBrowser/1.0',
        'Unknown',
        0,
        WebPushBrowserKind.other,
        false,
      ),
    ]) {
      final info = WebPushBrowserInfo.detect(
        userAgent: agent,
        platform: platform,
        maxTouchPoints: touches,
      );
      expect(info.kind, expected);
      expect(info.android, android);
    }
  });

  Widget guide(
    WebPushBrowserKind kind, {
    bool install = false,
    bool supported = true,
    String permission = 'default',
    bool android = false,
  }) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: WebNotificationSetupGuide(
        browser: WebPushBrowserInfo(kind, android: android),
        needsInstallation: install,
        supported: supported,
        permission: permission,
      ),
    ),
  );

  testWidgets('blocked Chrome shows browser and device permission steps', (
    tester,
  ) async {
    await pumpDailyPage(
      tester,
      guide(WebPushBrowserKind.chrome, permission: 'denied', android: true),
    );
    expect(find.text('Set up notifications on Chrome'), findsOneWidget);
    expect(
      find.textContaining('site information icon beside Chrome'),
      findsOneWidget,
    );
    expect(find.textContaining('Android Settings'), findsOneWidget);
    expect(find.textContaining('Check again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'iPad installation instructions appear even without PushManager',
    (tester) async {
      await pumpDailyPage(
        tester,
        guide(WebPushBrowserKind.appleMobile, install: true, supported: false),
      );
      expect(find.textContaining('Add to Home Screen'), findsOneWidget);
      expect(find.textContaining('Open as Web App'), findsOneWidget);
      expect(find.textContaining('Home Screen icon'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('installed Apple web app shows device permissions in Arabic', (
    tester,
  ) async {
    await pumpDailyPage(
      tester,
      guide(WebPushBrowserKind.appleMobile, permission: 'denied'),
      locale: const Locale('ar', 'EG'),
      brightness: Brightness.dark,
      scale: 3,
    );
    expect(find.textContaining('إعدادات الجهاز'), findsOneWidget);
    expect(find.textContaining('تحقق مرة أخرى'), findsOneWidget);
    expect(find.textContaining('إضافة إلى الشاشة الرئيسية'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported browser gets instructions for a supported browser', (
    tester,
  ) async {
    await pumpDailyPage(
      tester,
      guide(WebPushBrowserKind.other, supported: false),
    );
    expect(find.textContaining('Open Muslim over HTTPS'), findsOneWidget);
    expect(find.textContaining('Tap Enable on this browser'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (kind, text) in [
    (WebPushBrowserKind.chrome, 'enable background apps in Chrome Settings'),
    (WebPushBrowserKind.edge, "Edge's address bar"),
    (WebPushBrowserKind.firefox, 'Permissions in Firefox settings'),
    (WebPushBrowserKind.safari, 'Safari Settings, select Websites'),
  ]) {
    testWidgets('shows desktop ${kind.name} permission instructions', (
      tester,
    ) async {
      await pumpDailyPage(tester, guide(kind));
      expect(find.textContaining(text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
