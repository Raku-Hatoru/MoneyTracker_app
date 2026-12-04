import '../entities/auth_entities.dart';

abstract interface class AuthRepository {
  Future<AuthSessionEntity?> restoreSession();
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<void> updateFcmToken(String fcmToken);
}
