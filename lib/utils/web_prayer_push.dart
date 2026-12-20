import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/constants.dart';
import 'api_utils.dart';
import 'helper.dart';
import 'prayer_notification_text.dart';
import 'web_push_browser.dart';

final webPrayerPush = WebPrayerPush();

class WebPushRequestFailure implements Exception {
  const WebPushRequestFailure(this.statusCode);
  final int statusCode;
}

class WebPrayerPush {
  final browser = WebPushBrowser();
  static const _tokenKey = 'webPrayerPushToken';
  static const _prayersKey = 'webPrayerPushChoices';
  static const _pendingRemovalKey = 'webPrayerPushPendingRemoval';
  Future<void> _pending = Future.value();
  String? _lastRegistration;
  DateTime? _retryAt;

  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  String? token(SharedPreferences prefs) => prefs.getString(_tokenKey);
  bool pendingRemoval(SharedPreferences prefs) =>
      prefs.getBool(_pendingRemovalKey) ?? false;

  Map<String, int?> choices(SharedPreferences prefs) {
    final saved = prefs.getString(_prayersKey);
    if (saved != null) {
      try {
        final data = jsonDecode(saved) as Map<String, dynamic>;
        return {
          for (final name in PRAYER_NAMES)
            if (data.containsKey(name)) name: data[name] as int?,
        };
      } on FormatException {
        // Ignore a malformed local preference and use the defaults.
      } on TypeError {
        // Ignore a malformed local preference and use the defaults.
      }
    }
    return {
      for (final name in PRAYER_NAMES)
        if (name != 'Sunrise') name: null,
    };
  }

  Future<http.Response> _request(
    String method,
    String path, {
    String? token,
    String? body,
  }) async {
    final client = http.Client();
    try {
      final request = http.Request(
        method,
        Uri.parse('${MUSLIM_API_URL}v1/web-push/$path'),
      );
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = body;
      }
      final result = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (result.statusCode < 200 || result.statusCode >= 300) {
        throw WebPushRequestFailure(result.statusCode);
      }
      return result;
    } finally {
      client.close();
    }
  }

  Map<String, dynamic> _object(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

  Future<String> prepare() async {
    final response = await _request('GET', 'config');
    await browser.prepare();
    return _object(response)['public_key'] as String;
  }

  Future<String?> _registrationBody(
    SharedPreferences prefs,
    Map<String, dynamic> subscription,
    Map<String, int?> prayers,
  ) async {
    final location = await getSavedLocation();
    if (location['error'] != '') return null;
    final path = await constructAPIParameters(
      '',
      'today',
      location,
      Future.value(prefs),
    );
    if (path == null) return null;
    final settings = Uri.parse(path).queryParameters;
    return jsonEncode({
      'subscription': subscription,
      'settings': {
        'latitude': num.parse(settings['latitude']!),
        'longitude': num.parse(settings['longitude']!),
        'method': int.tryParse(settings['method'] ?? ''),
        'school': int.tryParse(settings['school'] ?? '') ?? 0,
        'tune': settings['tune']!.split(',').map(int.parse).toList(),
        'locale': PrayerNotificationText.localeFor(prefs).startsWith('ar')
            ? 'ar'
            : 'en',
        'prayers': prayers,
      },
    });
  }

  Future<Map<String, dynamic>> _store(
    SharedPreferences prefs,
    String token,
    Map<String, dynamic> subscription,
    Map<String, int?> prayers,
  ) async {
    final body = await _registrationBody(prefs, subscription, prayers);
    if (body == null) throw StateError('A saved prayer location is required');
    final response = await _request(
      'PUT',
      'subscription',
      token: token,
      body: body,
    );
    _lastRegistration = body;
    await prefs.setString(_prayersKey, jsonEncode(prayers));
    await _cleanupLegacySubscription();
    return _object(response);
  }

  Future<void> _cleanupLegacySubscription() async {
    // Only remove the old subscription after the API has accepted the new one.
    // A failed cleanup must not invalidate an otherwise working registration.
    try {
      await browser.unsubscribeLegacy();
    } catch (_) {
      // A later successful sync can retry this cleanup.
    }
  }

  Future<Map<String, dynamic>> enable(
    SharedPreferences prefs,
    String publicKey,
    Map<String, int?> prayers,
  ) async {
    final active = await browser.subscribe(publicKey);
    return _serialize(() async {
      await prefs.reload();
      final random = Random.secure();
      final credential =
          token(prefs) ??
          base64Url
              .encode(List.generate(32, (_) => random.nextInt(256)))
              .replaceAll('=', '');
      if (!await prefs.setString(_tokenKey, credential)) {
        throw StateError('Could not save subscription token');
      }
      await prefs.remove(_pendingRemovalKey);
      await prefs.setString(_prayersKey, jsonEncode(prayers));
      try {
        return await _store(prefs, credential, active, prayers);
      } on WebPushRequestFailure catch (error) {
        if (error.statusCode == 409) await browser.unsubscribe();
        rethrow;
      }
    });
  }

  Future<Map<String, dynamic>> save(
    SharedPreferences prefs,
    Map<String, int?> prayers,
  ) => _serialize(() async {
    final active = await browser.current();
    if (active == null || token(prefs) == null) {
      throw StateError('Subscription expired');
    }
    return _store(prefs, token(prefs)!, active, prayers);
  });

  Future<void> _remove(SharedPreferences prefs) async {
    final credential = token(prefs);
    if (credential == null) return;
    _lastRegistration = null;
    if (!await prefs.setBool(_pendingRemovalKey, true)) {
      throw StateError('Could not save removal');
    }
    try {
      await _request('DELETE', 'subscription', token: credential);
      await prefs.remove(_tokenKey);
      await prefs.remove(_pendingRemovalKey);
    } finally {
      try {
        await browser.unsubscribe();
      } finally {
        await browser.unsubscribeLegacy();
      }
    }
  }

  Future<void> disable(SharedPreferences prefs) =>
      _serialize(() => _remove(prefs));

  Future<void> test(SharedPreferences prefs) async {
    final credential = token(prefs);
    if (credential == null || pendingRemoval(prefs)) {
      throw StateError('Subscription expired');
    }
    await _request('POST', 'test', token: credential);
  }

  Future<Map<String, dynamic>?> status(SharedPreferences prefs) async {
    final credential = token(prefs);
    if (credential == null || pendingRemoval(prefs)) return null;
    try {
      return _object(await _request('GET', 'subscription', token: credential));
    } on WebPushRequestFailure catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<bool> sync(
    Future<SharedPreferences> preferences, {
    bool automatic = false,
  }) async {
    if (!kIsWeb) return true;
    final prefs = await preferences;
    if (token(prefs) == null) return true;
    return _serialize(() async {
      final credential = token(prefs);
      if (credential == null) return true;
      if (automatic && _retryAt?.isAfter(DateTime.now()) == true) return false;
      try {
        if (pendingRemoval(prefs) || browser.permission == 'denied') {
          await _remove(prefs);
          return true;
        }
        var active = await browser.current();
        if (active == null && browser.permission == 'granted') {
          // Existing users may still have a subscription on the root service
          // worker. Reconnect using the dedicated registration when permitted.
          active = await browser.subscribe(await prepare());
        }
        if (active == null) return false;
        final body = await _registrationBody(prefs, active, choices(prefs));
        if (body == null) return false;
        if (body != _lastRegistration || !automatic) {
          await _request('PUT', 'subscription', token: credential, body: body);
          _lastRegistration = body;
          await _cleanupLegacySubscription();
        }
        _retryAt = null;
        return true;
      } catch (_) {
        _retryAt = DateTime.now().add(const Duration(minutes: 1));
        return false;
      }
    });
  }
}
