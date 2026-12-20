import 'web_push_browser_info.dart';

class WebPushBrowser {
  WebPushBrowserInfo get info =>
      const WebPushBrowserInfo(WebPushBrowserKind.other);
  bool get supported => false;
  bool get needsInstallation => false;
  String get permission => 'default';

  Future<void> prepare() async {}
  Future<Map<String, dynamic>?> current() async => null;
  Future<Map<String, dynamic>> subscribe(String publicKey) async =>
      throw UnsupportedError('Web push requires a browser');
  Future<void> unsubscribe() async {}
  Future<void> unsubscribeLegacy() async {}
}
