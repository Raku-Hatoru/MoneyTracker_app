import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import 'planning_models.dart';

class PlanningRepository {
  const PlanningRepository(this._dio);

  final Dio _dio;

  // --- Budgets (#4) ---
  Future<List<BudgetEntity>> fetchBudgets(int month, int year) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/budgets',
      queryParameters: {'month': month, 'year': year},
    );
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => BudgetEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBudget({
    int? existingId,
    required int categoryId,
    required int month,
    required int year,
    required int limitAmount,
  }) async {
    if (existingId != null) {
      await _dio.put<Map<String, dynamic>>(
        '/budgets/$existingId',
        data: {'limit_amount': limitAmount},
      );
    } else {
      await _dio.post<Map<String, dynamic>>(
        '/budgets',
        data: {
          'category_id': categoryId,
          'period_month': month,
          'period_year': year,
          'limit_amount': limitAmount,
        },
      );
    }
  }

  Future<void> deleteBudget(int id) => _dio.delete('/budgets/$id');

  // --- Recurring Transactions (#3) ---
  Future<List<RecurringTransactionEntity>> fetchRecurring() async {
    final res = await _dio.get<Map<String, dynamic>>('/recurring-transactions');
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) =>
            RecurringTransactionEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRecurring({
    int? existingId,
    required int walletId,
    required int categoryId,
    required String type,
    required int amount,
    required String title,
    required String frequency,
    required String startDate,
  }) async {
    final payload = {
      'wallet_id': walletId,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'title': title,
      'frequency': frequency,
      'start_date': startDate,
    };
    if (existingId != null) {
      await _dio.put('/recurring-transactions/$existingId', data: payload);
    } else {
      await _dio.post('/recurring-transactions', data: payload);
    }
  }

  Future<void> toggleRecurring(int id) =>
      _dio.patch('/recurring-transactions/$id/toggle');

  Future<void> deleteRecurring(int id) =>
      _dio.delete('/recurring-transactions/$id');

  // --- Savings Goals (#5) ---
  Future<List<SavingsGoalEntity>> fetchSavingsGoals() async {
    final res = await _dio.get<Map<String, dynamic>>('/savings-goals');
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => SavingsGoalEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createSavingsGoal({
    required String name,
    required int targetAmount,
    String? targetDate,
    String colorHex = '#465B8B',
  }) async {
    await _dio.post('/savings-goals', data: {
      'name': name,
      'target_amount': targetAmount,
      if (targetDate != null && targetDate.isNotEmpty) 'target_date': targetDate,
      'color_hex': colorHex,
      'icon': 'savings',
    });
  }

  Future<void> addSavingsDeposit({
    required int goalId,
    required int amount,
    required String depositDate,
    String? note,
  }) async {
    await _dio.post('/savings-goals/$goalId/deposits', data: {
      'amount': amount,
      'deposit_date': depositDate,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  Future<void> deleteSavingsGoal(int id) => _dio.delete('/savings-goals/$id');

  // --- Debts & Receivables (#6) ---
  Future<List<DebtEntity>> fetchDebts() async {
    final res = await _dio.get<Map<String, dynamic>>('/debts');
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => DebtEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createDebt({
    required String type,
    required String partyName,
    required int amount,
    required String dueDate,
    String? note,
  }) async {
    await _dio.post('/debts', data: {
      'type': type,
      'party_name': partyName,
      'amount': amount,
      'due_date': dueDate,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  Future<void> toggleDebtPaid(int id) => _dio.patch('/debts/$id/mark-paid');

  Future<void> deleteDebt(int id) => _dio.delete('/debts/$id');

  // --- Bill Reminders (#7) ---
  Future<List<BillReminderEntity>> fetchBills() async {
    final res = await _dio.get<Map<String, dynamic>>('/bill-reminders');
    final list = (res.data?['data'] as List<dynamic>?) ?? const [];
    return list
        .map((e) => BillReminderEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createBill({
    required String title,
    required int amount,
    required String dueDate,
    int? categoryId,
    bool isRecurringMonthly = false,
    int remindDaysBefore = 3,
  }) async {
    await _dio.post('/bill-reminders', data: {
      'title': title,
      'amount': amount,
      'due_date': dueDate,
      if (categoryId != null) 'category_id': categoryId,
      'is_recurring_monthly': isRecurringMonthly,
      'remind_days_before': remindDaysBefore,
    });
  }

  Future<void> markBillPaid(int id) =>
      _dio.patch('/bill-reminders/$id/mark-paid');

  Future<void> deleteBill(int id) => _dio.delete('/bill-reminders/$id');
}

final planningRepositoryProvider = Provider<PlanningRepository>(
  (ref) => PlanningRepository(ref.watch(dioProvider)),
);
