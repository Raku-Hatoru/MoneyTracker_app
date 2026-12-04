import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/notifications/fcm_service.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/entities/auth_entities.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSessionEntity?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthSessionEntity?> {
  @override
  FutureOr<AuthSessionEntity?> build() async {
    ref.listen<int>(unauthorizedEventProvider, (previous, next) {
      if (next > (previous ?? 0)) {
        unawaited(_handleRemoteUnauthorized());
      }
    });

    final repo = ref.read(authRepositoryProvider);
    try {
      final session = await repo.restoreSession();
      if (session != null) {
        unawaited(ref.read(fcmServiceProvider).syncCurrentToken());
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await repo.login(email: email.trim(), password: password);
      unawaited(ref.read(fcmServiceProvider).syncCurrentToken());
      return session;
    });
  }

  Future<void> refreshProfile() async {
    final repo = ref.read(authRepositoryProvider);
    final restored = await repo.restoreSession();
    state = AsyncData(restored);
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncData(null);
  }

  Future<void> _handleRemoteUnauthorized() async {
    await ref.read(appDatabaseProvider).clearAllCache();
    state = const AsyncData(null);
  }
}
