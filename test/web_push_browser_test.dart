@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/utils/web_push_browser_web.dart';
import 'package:web/web.dart' as web;

JSObject fakeRegistration(String scope, String script, void Function() onStop) {
  final subscription = JSObject()
    ..setProperty(
      'endpoint'.toJS,
      'https://fcm.googleapis.com/fcm/send/test'.toJS,
    )
    ..setProperty(
      'getKey'.toJS,
      ((JSString name) => Uint8List(
        name.toDart == 'auth' ? 16 : 65,
      ).buffer.toJS).toJS,
    )
    ..setProperty(
      'unsubscribe'.toJS,
      (() {
        onStop();
        return Future.value(true.toJS).toJS;
      }).toJS,
    );
  final pushManager = JSObject()
    ..setProperty(
      'getSubscription'.toJS,
      (() => Future.value(subscription).toJS).toJS,
    );
  return JSObject()
    ..setProperty('scope'.toJS, scope.toJS)
    ..setProperty(
      'active'.toJS,
      {'scriptURL': script, 'state': 'activated'}.jsify(),
    )
    ..setProperty('pushManager'.toJS, pushManager);
}

void main() {
  test(
    'notification registration survives replacement of the root worker',
    () async {
      final base = Uri.parse(web.document.baseURI);
      final rootScope = base.toString();
      final pushScope = base.resolve('prayer-push/').toString();
      final pushScript = base.resolve('prayer-push-sw.js').toString();
      var legacyStops = 0;
      var pushStops = 0;
      var root = fakeRegistration(
        rootScope,
        base.resolve('push-sw.js').toString(),
        () => legacyStops++,
      );
      final push = fakeRegistration(pushScope, pushScript, () => pushStops++);
      var registered = false;
      String? requestedScript, requestedScope;
      final container = web.window.navigator.serviceWorker;
      final originalRegister = container.getProperty<JSFunction>(
        'register'.toJS,
      );
      final originalGet = container.getProperty<JSFunction>(
        'getRegistration'.toJS,
      );
      addTearDown(() {
        container.setProperty('register'.toJS, originalRegister);
        container.setProperty('getRegistration'.toJS, originalGet);
      });
      container.setProperty(
        'register'.toJS,
        ((JSString script, JSObject options) {
          requestedScript = script.toDart;
          requestedScope = options.getProperty<JSString>('scope'.toJS).toDart;
          registered = true;
          return Future.value(push).toJS;
        }).toJS,
      );
      container.setProperty(
        'getRegistration'.toJS,
        ((JSString url) {
          return Future.value(
            registered && url.toDart == pushScope ? push : root,
          ).toJS;
        }).toJS,
      );

      final browser = WebPushBrowser();
      expect(await browser.current(), isNull);
      await browser.prepare();
      expect(requestedScript, pushScript);
      expect(requestedScope, pushScope);
      expect(await browser.current(), isNotNull);

      // Flutter can replace the root worker on every page load. The separate
      // prayer subscription remains discoverable in a new browser instance.
      root = fakeRegistration(
        rootScope,
        base.resolve('flutter_service_worker.js').toString(),
        () => legacyStops++,
      );
      final reopened = WebPushBrowser();
      expect(await reopened.current(), isNotNull);
      await reopened.unsubscribeLegacy();
      expect(legacyStops, 1);
      expect(pushStops, 0);
      await reopened.unsubscribe();
      expect(pushStops, 1);
    },
  );
}
