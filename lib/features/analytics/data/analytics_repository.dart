import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../planning/presentation/planning_providers.dart';
import 'analytics_overview_models.dart';

class AnalyticsRepository {
  const AnalyticsRepository(this._dio);

  final Dio _dio;

  Future<AnalyticsOverviewPayload> fetchOverview(int month, int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/analytics/overview',
      queryParameters: {'month': month, 'year': year},
    );
    return AnalyticsOverviewPayload.fromJson(
      (res.data?['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<void> confirmSubscription(SubscriptionCandidateEntity candidate) async {
    await _dio.post<Map<String, dynamic>>(
      '/analytics/subscriptions/confirm',
      data: {
        'signature': candidate.signature,
        'title': candidate.title,
        'wallet_id': candidate.walletId,
        'category_id': candidate.categoryId,
        'amount': candidate.estimatedAmount,
        'frequency': candidate.interval,
        'next_run_date': candidate.nextExpectedDate,
      },
    );
  }

  Future<void> dismissSubscription(String signature) async {
    await _dio.post<Map<String, dynamic>>(
      '/analytics/subscriptions/dismiss',
      data: {'signature': signature},
    );
  }
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepository(ref.watch(dioProvider)),
);

final analyticsPeriodProvider = StateProvider<({int month, int year})>((ref) {
  final now = DateTime.now();
  return (month: now.month, year: now.year);
});

final analyticsOverviewControllerProvider =
    AsyncNotifierProvider<AnalyticsOverviewController, AnalyticsOverviewPayload?>(
  AnalyticsOverviewController.new,
);

class AnalyticsOverviewController
    extends AsyncNotifier<AnalyticsOverviewPayload?> {
  @override
  FutureOr<AnalyticsOverviewPayload?> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return null;
    final period = ref.watch(analyticsPeriodProvider);
    return ref
        .read(analyticsRepositoryProvider)
        .fetchOverview(period.month, period.year);
  }

  Future<void> refresh() async {
    final period = ref.read(analyticsPeriodProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(analyticsRepositoryProvider)
          .fetchOverview(period.month, period.year),
    );
  }

  Future<void> confirmSubscription(
    SubscriptionCandidateEntity candidate,
  ) async {
    await ref
        .read(analyticsRepositoryProvider)
        .confirmSubscription(candidate);
    ref.invalidate(recurringControllerProvider);
    await refresh();
  }

  Future<void> dismissSubscription(String signature) async {
    await ref
        .read(analyticsRepositoryProvider)
        .dismissSubscription(signature);
    await refresh();
  }
}
