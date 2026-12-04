import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../analytics/data/analytics_repository.dart';
import '../../analytics/data/heatmap_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../dashboard/presentation/dashboard_provider.dart';
import '../../notifications/presentation/notifications_provider.dart';
import '../../planning/presentation/planning_providers.dart';
import '../../reports/data/report_repository.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../data/repositories/transactions_repository.dart';
import '../domain/entities/transaction_entity.dart';

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return const TransactionFilter();
});

final tagsProvider = FutureProvider<List<TagEntity>>((ref) async {
  final session = ref.watch(authControllerProvider).valueOrNull;
  if (session == null) return const [];
  return ref.read(transactionsRepositoryProvider).fetchTags();
});

final transactionsControllerProvider =
    AsyncNotifierProvider<TransactionsController, TransactionFeedResult>(
  TransactionsController.new,
);

class TransactionsController extends AsyncNotifier<TransactionFeedResult> {
  @override
  FutureOr<TransactionFeedResult> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) {
      return const TransactionFeedResult(
        transactions: [],
        summary: TransactionSummaryEntity.empty,
        wallets: [],
        fromCache: false,
      );
    }

    final filter = ref.watch(transactionFilterProvider);
    final repo = ref.read(transactionsRepositoryProvider);

    if (filter.isEmpty) {
      final cached = await repo.getCachedFeed();
      if (cached != null) {
        unawaited(_fetchAndSync(filter));
        return cached;
      }
    }

    try {
      final fresh = await repo.fetchTransactions(filter);
      if (fresh.wallets.isNotEmpty) {
        unawaited(
          ref.read(walletsProvider.notifier).syncWallets(fresh.wallets),
        );
      }
      return fresh;
    } catch (e) {
      if (filter.isEmpty) {
        final fallback = await repo.getCachedFeed();
        if (fallback != null) return fallback;
      }
      rethrow;
    }
  }

  Future<void> _fetchAndSync(TransactionFilter filter) async {
    final repo = ref.read(transactionsRepositoryProvider);
    try {
      final fresh = await repo.fetchTransactions(filter);
      if (fresh.wallets.isNotEmpty) {
        await ref.read(walletsProvider.notifier).syncWallets(fresh.wallets);
      }
      state = AsyncData(fresh);
    } catch (_) {}
  }

  Future<void> refresh() async {
    final filter = ref.read(transactionFilterProvider);
    final repo = ref.read(transactionsRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final fresh = await repo.fetchTransactions(filter);
      if (fresh.wallets.isNotEmpty) {
        await ref.read(walletsProvider.notifier).syncWallets(fresh.wallets);
      }
      return fresh;
    });
  }

  Future<void> saveTransaction({
    int? existingId,
    required String type,
    required int amount,
    required int walletId,
    int? destinationWalletId,
    int? categoryId,
    int? subcategoryId,
    required String transactionDate,
    String? note,
    List<String> tags = const [],
    File? receiptFile,
    bool removeReceipt = false,
  }) async {
    final repo = ref.read(transactionsRepositoryProvider);
    final updatedWallets = await repo.saveTransaction(
      existingId: existingId,
      type: type,
      amount: amount,
      walletId: walletId,
      destinationWalletId: destinationWalletId,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      transactionDate: transactionDate,
      note: note,
      tags: tags,
      receiptFile: receiptFile,
      removeReceipt: removeReceipt,
    );

    if (updatedWallets.isNotEmpty) {
      await ref.read(walletsProvider.notifier).syncWallets(updatedWallets);
    }
    ref.invalidate(tagsProvider);
    ref.invalidate(budgetsControllerProvider);
    ref.invalidate(notificationsControllerProvider);
    ref.invalidate(dashboardControllerProvider);
    ref.invalidate(monthlyReportProvider);
    ref.invalidate(yearlyReportProvider);
    ref.invalidate(heatmapProvider);
    ref.invalidate(analyticsOverviewControllerProvider);
    await refresh();
  }

  Future<void> deleteTransaction(int id) async {
    final repo = ref.read(transactionsRepositoryProvider);
    final updatedWallets = await repo.deleteTransaction(id);
    if (updatedWallets.isNotEmpty) {
      await ref.read(walletsProvider.notifier).syncWallets(updatedWallets);
    }
    ref.invalidate(budgetsControllerProvider);
    ref.invalidate(dashboardControllerProvider);
    ref.invalidate(monthlyReportProvider);
    ref.invalidate(yearlyReportProvider);
    ref.invalidate(heatmapProvider);
    ref.invalidate(analyticsOverviewControllerProvider);
    await refresh();
  }
}
