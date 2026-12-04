import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../transactions/data/models/transaction_models.dart';
import '../../transactions/domain/entities/transaction_entity.dart';
import 'heatmap_models.dart';

class HeatmapRepository {
  const HeatmapRepository(this._dio);

  final Dio _dio;

  Future<CalendarHeatmapPayload> fetchHeatmap(int month, int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/analytics/calendar-heatmap',
      queryParameters: {'month': month, 'year': year},
    );
    return CalendarHeatmapPayload.fromJson(
      (res.data?['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<List<TransactionEntity>> fetchDayExpenses(String date) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/transactions',
      queryParameters: {
        'type': 'expense',
        'date_from': date,
        'date_to': date,
        'per_page': 50,
      },
    );
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final heatmapRepositoryProvider = Provider<HeatmapRepository>(
  (ref) => HeatmapRepository(ref.watch(dioProvider)),
);

final heatmapPeriodProvider = StateProvider<({int month, int year})>((ref) {
  final now = DateTime.now();
  return (month: now.month, year: now.year);
});

final heatmapProvider = FutureProvider<CalendarHeatmapPayload?>((ref) async {
  final session = ref.watch(authControllerProvider).valueOrNull;
  if (session == null) return null;
  final period = ref.watch(heatmapPeriodProvider);
  return ref
      .read(heatmapRepositoryProvider)
      .fetchHeatmap(period.month, period.year);
});

final selectedHeatmapDateProvider = StateProvider<String?>((ref) => null);

final dayTransactionsProvider =
    FutureProvider<List<TransactionEntity>>((ref) async {
  final date = ref.watch(selectedHeatmapDateProvider);
  if (date == null || date.isEmpty) return const [];
  return ref.read(heatmapRepositoryProvider).fetchDayExpenses(date);
});
