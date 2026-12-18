import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

class WebPushBrowser {
  web.ServiceWorkerRegistration? _registration;

  bool get needsInstallation {
    final navigator = web.window.navigator;
    final mobileApple =
        RegExp(r'iPhone|iPad|iPod').hasMatch(navigator.userAgent) ||
        (navigator.platform == 'MacIntel' && navigator.maxTouchPoints > 1);
    return mobileApple &&
        !web.window.matchMedia('(display-mode: standalone)').matches &&
        navigator.getProperty<JSBoolean?>('standalone'.toJS)?.toDart != true;
  }

  bool get supported =>
      web.window.isSecureContext &&
      web.window.hasProperty('Notification'.toJS).toDart &&
      web.window.hasProperty('PushManager'.toJS).toDart &&
      web.window.navigator.hasProperty('serviceWorker'.toJS).toDart;

  String get permission => supported ? web.Notification.permission : 'default';

  Uri get _base => Uri.parse(web.document.baseURI);

  Future<void> prepare() async {
    final script = _base.resolve('push-sw.js').toString();
    final registration = await web.window.navigator.serviceWorker
        .register(script.toJS)
        .toDart
        .timeout(const Duration(seconds: 12));
    for (var attempt = 0; attempt < 60; attempt++) {
      if (registration.active?.scriptURL == script &&
          registration.active?.state == 'activated') {
        _registration = registration;
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    throw StateError('The notification service worker did not activate');
  }

  Future<web.PushSubscription?> _current() async {
    if (!supported) return null;
    final registration =
        _registration ??
        await web.window.navigator.serviceWorker
            .getRegistration(_base.toString())
            .toDart
            .timeout(const Duration(seconds: 5));
    if (registration == null ||
        registration.active?.scriptURL !=
            _base.resolve('push-sw.js').toString()) {
      return null;
    }
    return registration.pushManager.getSubscription().toDart.timeout(
      const Duration(seconds: 5),
    );
  }

  Map<String, dynamic> _json(web.PushSubscription subscription) {
    String key(String name) =>
        base64Url.encode(subscription.getKey(name)!.toDart.asUint8List());
    return {
      'endpoint': subscription.endpoint,
      'keys': {'p256dh': key('p256dh'), 'auth': key('auth')},
    };
  }

  Future<Map<String, dynamic>?> current() async {
    final subscription = await _current();
    return subscription == null ? null : _json(subscription);
  }

  Future<Map<String, dynamic>> subscribe(String publicKey) async {
    // Start the request synchronously from the button's gesture on Safari.
    final subscription = await _registration!.pushManager
        .subscribe(
          web.PushSubscriptionOptionsInit(
            userVisibleOnly: true,
            applicationServerKey: base64Url
                .decode(base64Url.normalize(publicKey))
                .toJS,
          ),
        )
        .toDart;
    return _json(subscription);
  }

  Future<void> unsubscribe() async {
    final subscription = await _current();
    if (subscription != null) {
      await subscription.unsubscribe().toDart.timeout(
        const Duration(seconds: 8),
      );
    }
  }
}
