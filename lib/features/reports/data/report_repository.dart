import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/presentation/auth_controller.dart';
import 'report_models.dart';

class ReportRepository {
  const ReportRepository(this._dio);

  final Dio _dio;

  Future<ReportPayload> fetchMonthly(int month, int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/reports/monthly',
      queryParameters: {'month': month, 'year': year},
    );
    return ReportPayload.fromJson(
      (res.data?['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<ReportPayload> fetchYearly(int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/reports/yearly',
      queryParameters: {'year': year},
    );
    return ReportPayload.fromJson(
      (res.data?['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(dioProvider)),
);

final reportPeriodProvider = StateProvider<({int month, int year})>((ref) {
  final now = DateTime.now();
  return (month: now.month, year: now.year);
});

final monthlyReportProvider = FutureProvider<ReportPayload?>((ref) async {
  final session = ref.watch(authControllerProvider).valueOrNull;
  if (session == null) return null;
  final period = ref.watch(reportPeriodProvider);
  return ref
      .read(reportRepositoryProvider)
      .fetchMonthly(period.month, period.year);
});

final yearlyReportProvider = FutureProvider<ReportPayload?>((ref) async {
  final session = ref.watch(authControllerProvider).valueOrNull;
  if (session == null) return null;
  final period = ref.watch(reportPeriodProvider);
  return ref.read(reportRepositoryProvider).fetchYearly(period.year);
});
