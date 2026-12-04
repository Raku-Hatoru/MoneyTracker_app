import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/planning_models.dart';
import '../data/planning_repository.dart';

final budgetPeriodProvider = StateProvider<({int month, int year})>((ref) {
  final now = DateTime.now();
  return (month: now.month, year: now.year);
});

final budgetsControllerProvider =
    AsyncNotifierProvider<BudgetsController, List<BudgetEntity>>(
  BudgetsController.new,
);

class BudgetsController extends AsyncNotifier<List<BudgetEntity>> {
  @override
  FutureOr<List<BudgetEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];
    final period = ref.watch(budgetPeriodProvider);
    return ref
        .read(planningRepositoryProvider)
        .fetchBudgets(period.month, period.year);
  }

  Future<void> refresh() async {
    final period = ref.read(budgetPeriodProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(planningRepositoryProvider)
          .fetchBudgets(period.month, period.year),
    );
  }

  Future<void> saveBudget({
    int? existingId,
    required int categoryId,
    required int limitAmount,
  }) async {
    final period = ref.read(budgetPeriodProvider);
    await ref.read(planningRepositoryProvider).saveBudget(
          existingId: existingId,
          categoryId: categoryId,
          month: period.month,
          year: period.year,
          limitAmount: limitAmount,
        );
    await refresh();
  }

  Future<void> deleteBudget(int id) async {
    await ref.read(planningRepositoryProvider).deleteBudget(id);
    await refresh();
  }
}

final recurringControllerProvider =
    AsyncNotifierProvider<RecurringController, List<RecurringTransactionEntity>>(
  RecurringController.new,
);

class RecurringController
    extends AsyncNotifier<List<RecurringTransactionEntity>> {
  @override
  FutureOr<List<RecurringTransactionEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];
    return ref.read(planningRepositoryProvider).fetchRecurring();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(planningRepositoryProvider).fetchRecurring(),
    );
  }

  Future<void> save({
    int? existingId,
    required int walletId,
    required int categoryId,
    required String type,
    required int amount,
    required String title,
    required String frequency,
    required String startDate,
  }) async {
    await ref.read(planningRepositoryProvider).saveRecurring(
          existingId: existingId,
          walletId: walletId,
          categoryId: categoryId,
          type: type,
          amount: amount,
          title: title,
          frequency: frequency,
          startDate: startDate,
        );
    await refresh();
  }

  Future<void> toggle(int id) async {
    await ref.read(planningRepositoryProvider).toggleRecurring(id);
    await refresh();
  }

  Future<void> delete(int id) async {
    await ref.read(planningRepositoryProvider).deleteRecurring(id);
    await refresh();
  }
}

final savingsGoalsControllerProvider =
    AsyncNotifierProvider<SavingsGoalsController, List<SavingsGoalEntity>>(
  SavingsGoalsController.new,
);

class SavingsGoalsController extends AsyncNotifier<List<SavingsGoalEntity>> {
  @override
  FutureOr<List<SavingsGoalEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];
    return ref.read(planningRepositoryProvider).fetchSavingsGoals();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(planningRepositoryProvider).fetchSavingsGoals(),
    );
  }

  Future<void> createGoal({
    required String name,
    required int targetAmount,
    String? targetDate,
    String colorHex = '#465B8B',
  }) async {
    await ref.read(planningRepositoryProvider).createSavingsGoal(
          name: name,
          targetAmount: targetAmount,
          targetDate: targetDate,
          colorHex: colorHex,
        );
    await refresh();
  }

  Future<void> addDeposit({
    required int goalId,
    required int amount,
    required String depositDate,
    String? note,
  }) async {
    await ref.read(planningRepositoryProvider).addSavingsDeposit(
          goalId: goalId,
          amount: amount,
          depositDate: depositDate,
          note: note,
        );
    await refresh();
  }

  Future<void> deleteGoal(int id) async {
    await ref.read(planningRepositoryProvider).deleteSavingsGoal(id);
    await refresh();
  }
}

final debtsControllerProvider =
    AsyncNotifierProvider<DebtsController, List<DebtEntity>>(
  DebtsController.new,
);

class DebtsController extends AsyncNotifier<List<DebtEntity>> {
  @override
  FutureOr<List<DebtEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];
    return ref.read(planningRepositoryProvider).fetchDebts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(planningRepositoryProvider).fetchDebts(),
    );
  }

  Future<void> createDebt({
    required String type,
    required String partyName,
    required int amount,
    required String dueDate,
    String? note,
  }) async {
    await ref.read(planningRepositoryProvider).createDebt(
          type: type,
          partyName: partyName,
          amount: amount,
          dueDate: dueDate,
          note: note,
        );
    await refresh();
  }

  Future<void> togglePaid(int id) async {
    await ref.read(planningRepositoryProvider).toggleDebtPaid(id);
    await refresh();
  }

  Future<void> deleteDebt(int id) async {
    await ref.read(planningRepositoryProvider).deleteDebt(id);
    await refresh();
  }
}

final billsControllerProvider =
    AsyncNotifierProvider<BillsController, List<BillReminderEntity>>(
  BillsController.new,
);

class BillsController extends AsyncNotifier<List<BillReminderEntity>> {
  @override
  FutureOr<List<BillReminderEntity>> build() async {
    final session = ref.watch(authControllerProvider).valueOrNull;
    if (session == null) return const [];
    return ref.read(planningRepositoryProvider).fetchBills();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(planningRepositoryProvider).fetchBills(),
    );
  }

  Future<void> createBill({
    required String title,
    required int amount,
    required String dueDate,
    int? categoryId,
    bool isRecurringMonthly = false,
    int remindDaysBefore = 3,
  }) async {
    await ref.read(planningRepositoryProvider).createBill(
          title: title,
          amount: amount,
          dueDate: dueDate,
          categoryId: categoryId,
          isRecurringMonthly: isRecurringMonthly,
          remindDaysBefore: remindDaysBefore,
        );
    await refresh();
  }

  Future<void> markPaid(int id) async {
    await ref.read(planningRepositoryProvider).markBillPaid(id);
    await refresh();
  }

  Future<void> deleteBill(int id) async {
    await ref.read(planningRepositoryProvider).deleteBill(id);
    await refresh();
  }
}
