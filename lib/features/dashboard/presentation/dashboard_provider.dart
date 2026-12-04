import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../data/dashboard_models.dart';

class DashboardRepository {
  const DashboardRepository(this._dio);

  final Dio _dio;

  Future<DashboardPayload> fetchDashboard(int month, int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/dashboard',
      queryParameters: {'month': month, 'year': year},
    );
    return DashboardPayload.fromJson(
      (res.data?['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dioProvider)),
);

final dashboardPeriodProvider = StateProvider<({int month, int year})>((ref) {
  final now = DateTime.now();
  return (month: now.month, year: now.year);
});

final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, DashboardPayload?>(
  DashboardController.new,
);

class DashboardController extends AsyncNotifier<DashboardPayload?> {
  @override
  FutureOr<DashboardPayload?> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return null;

    final period = ref.watch(dashboardPeriodProvider);
    final payload = await ref
        .read(dashboardRepositoryProvider)
        .fetchDashboard(period.month, period.year);

    if (payload.wallets.isNotEmpty) {
      unawaited(
        ref.read(walletsProvider.notifier).syncWallets(payload.wallets),
      );
    }
    return payload;
  }

  Future<void> refresh() async {
    final period = ref.read(dashboardPeriodProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final payload = await ref
          .read(dashboardRepositoryProvider)
          .fetchDashboard(period.month, period.year);
      if (payload.wallets.isNotEmpty) {
        await ref.read(walletsProvider.notifier).syncWallets(payload.wallets);
      }
      return payload;
    });
  }
}
