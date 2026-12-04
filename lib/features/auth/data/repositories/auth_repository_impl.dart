import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remote,
    required this.tokenStorage,
    required this.database,
  });

  final AuthRemoteDataSource remote;
  final AuthTokenStorage tokenStorage;
  final AppDatabase database;

  @override
  Future<AuthSessionEntity?> restoreSession() async {
    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await remote.me();
      await _syncCache(response);
      return response.toEntity();
    } on AuthException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await tokenStorage.clearToken();
        await database.clearAllCache();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    final response = await remote.login(email: email, password: password);
    final token = response.token;
    if (token != null && token.isNotEmpty) {
      await tokenStorage.writeToken(token);
    }
    await _syncCache(response);
    return response.toEntity();
  }

  @override
  Future<void> logout() async {
    await remote.logout();
    await tokenStorage.clearToken();
    await database.clearAllCache();
  }

  @override
  Future<void> updateFcmToken(String fcmToken) {
    return remote.updateFcmToken(fcmToken);
  }

  Future<void> _syncCache(AuthResponseModel response) {
    return database.replaceUserCache(
      wallets: response.wallets.map((w) => w.toCompanion()).toList(),
      categories: response.categories.map((c) => c.toCompanion()).toList(),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    tokenStorage: ref.watch(authTokenStorageProvider),
    database: ref.watch(appDatabaseProvider),
  );
});
