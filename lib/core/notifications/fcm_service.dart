import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/repositories/auth_repository_impl.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class FcmBannerPayload {
  const FcmBannerPayload({
    required this.title,
    required this.body,
    required this.receivedAt,
  });

  final String title;
  final String body;
  final DateTime receivedAt;
}

final fcmForegroundMessageProvider =
    StateProvider<FcmBannerPayload?>((ref) => null);

class FcmService {
  FcmService(this._ref);

  final Ref _ref;
  bool _initialized = false;
  bool _firebaseReady = false;

  Future<void> initializeSafely() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
    } catch (e) {
      debugPrint(
        'FCM dev fallback: Firebase config belum tersedia ($e). '
        'Notifikasi in-app tetap aktif.',
      );
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _syncTokenToBackend(token);
      }

      messaging.onTokenRefresh.listen(_syncTokenToBackend);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ??
            (message.data['title'] as String?) ??
            'KRONO Notifikasi';
        final body = message.notification?.body ??
            (message.data['body'] as String?) ??
            '';

        _ref.read(fcmForegroundMessageProvider.notifier).state =
            FcmBannerPayload(
          title: title,
          body: body,
          receivedAt: DateTime.now(),
        );
      });
    } catch (e) {
      debugPrint('FCM setup warning: $e');
    }
  }

  Future<void> syncCurrentToken() async {
    if (!_firebaseReady) {
      await initializeSafely();
      return;
    }
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _syncTokenToBackend(token);
      }
    } catch (_) {}
  }

  Future<void> _syncTokenToBackend(String token) async {
    try {
      await _ref.read(authRepositoryProvider).updateFcmToken(token);
    } catch (e) {
      debugPrint('FCM token sync skipped: $e');
    }
  }
}

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService(ref));
