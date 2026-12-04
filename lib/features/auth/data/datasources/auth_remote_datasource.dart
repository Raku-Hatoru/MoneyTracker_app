import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../models/auth_models.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
          'device_name': 'krono-mobile',
        },
      );
      return AuthResponseModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapDioError(e, fallback: 'Gagal login. Periksa koneksi Anda.');
    }
  }

  Future<AuthResponseModel> me() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      return AuthResponseModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapDioError(e, fallback: 'Sesi tidak valid.');
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post<Map<String, dynamic>>('/auth/logout');
    } on DioException {
      // Ignore network errors on logout; local token & cache are still cleared.
    }
  }

  Future<void> updateFcmToken(String fcmToken) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        '/auth/fcm-token',
        data: {'fcm_token': fcmToken},
      );
    } on DioException catch (e) {
      throw _mapDioError(e, fallback: 'Gagal memperbarui FCM token.');
    }
  }

  AuthException _mapDioError(DioException e, {required String fallback}) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return AuthException(message, statusCode: e.response?.statusCode);
      }
    }
    return AuthException(fallback, statusCode: e.response?.statusCode);
  }
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioProvider));
});
