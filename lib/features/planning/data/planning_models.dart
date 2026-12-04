import '../../auth/data/models/auth_models.dart';
import '../../auth/domain/entities/auth_entities.dart';

class BudgetEntity {
  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.periodMonth,
    required this.periodYear,
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.percentage,
    required this.alertLevel,
    this.category,
  });

  final int id;
  final int categoryId;
  final int periodMonth;
  final int periodYear;
  final int limitAmount;
  final int spentAmount;
  final int remainingAmount;
  final double percentage;
  final String alertLevel; // 'safe'|'warning_75'|'critical_90'|'exceeded_100'
  final CategoryEntity? category;

  factory BudgetEntity.fromJson(Map<String, dynamic> json) {
    return BudgetEntity(
      id: (json['id'] as num).toInt(),
      categoryId: (json['category_id'] as num).toInt(),
      periodMonth: (json['period_month'] as num).toInt(),
      periodYear: (json['period_year'] as num).toInt(),
      limitAmount: (json['limit_amount'] as num).toInt(),
      spentAmount: (json['spent_amount'] as num?)?.toInt() ?? 0,
      remainingAmount: (json['remaining_amount'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      alertLevel: (json['alert_level'] as String?) ?? 'safe',
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }
}

class RecurringTransactionEntity {
  const RecurringTransactionEntity({
    required this.id,
    required this.walletId,
    required this.categoryId,
    this.subcategoryId,
    required this.type,
    required this.amount,
    required this.title,
    required this.frequency,
    required this.startDate,
    required this.nextRunDate,
    required this.isActive,
    this.wallet,
    this.category,
  });

  final int id;
  final int walletId;
  final int categoryId;
  final int? subcategoryId;
  final String type; // 'income'|'expense'
  final int amount;
  final String title;
  final String frequency; // 'daily'|'weekly'|'monthly'|'yearly'
  final String startDate;
  final String nextRunDate;
  final bool isActive;
  final WalletEntity? wallet;
  final CategoryEntity? category;

  factory RecurringTransactionEntity.fromJson(Map<String, dynamic> json) {
    return RecurringTransactionEntity(
      id: (json['id'] as num).toInt(),
      walletId: (json['wallet_id'] as num).toInt(),
      categoryId: (json['category_id'] as num).toInt(),
      subcategoryId: (json['subcategory_id'] as num?)?.toInt(),
      type: json['type'] as String,
      amount: (json['amount'] as num).toInt(),
      title: json['title'] as String,
      frequency: json['frequency'] as String,
      startDate: _dateOnly(json['start_date'] as String),
      nextRunDate: _dateOnly(json['next_run_date'] as String),
      isActive: (json['is_active'] as bool?) ?? true,
      wallet: json['wallet'] is Map<String, dynamic>
          ? WalletModel.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SavingsDepositEntity {
  const SavingsDepositEntity({
    required this.id,
    required this.amount,
    required this.depositDate,
    this.note,
  });

  final int id;
  final int amount;
  final String depositDate;
  final String? note;

  factory SavingsDepositEntity.fromJson(Map<String, dynamic> json) {
    return SavingsDepositEntity(
      id: (json['id'] as num).toInt(),
      amount: (json['amount'] as num).toInt(),
      depositDate: _dateOnly(json['deposit_date'] as String),
      note: json['note'] as String?,
    );
  }
}

class SavingsGoalEntity {
  const SavingsGoalEntity({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    this.targetDate,
    required this.colorHex,
    required this.icon,
    required this.progressPercent,
    this.estimatedCompletionDate,
    this.deposits = const [],
  });

  final int id;
  final String name;
  final int targetAmount;
  final int currentAmount;
  final String? targetDate;
  final String colorHex;
  final String icon;
  final double progressPercent;
  final String? estimatedCompletionDate;
  final List<SavingsDepositEntity> deposits;

  factory SavingsGoalEntity.fromJson(Map<String, dynamic> json) {
    final rawDeposits = (json['deposits'] as List<dynamic>?) ?? const [];
    return SavingsGoalEntity(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      targetAmount: (json['target_amount'] as num).toInt(),
      currentAmount: (json['current_amount'] as num).toInt(),
      targetDate: json['target_date'] != null
          ? _dateOnly(json['target_date'] as String)
          : null,
      colorHex: (json['color_hex'] as String?) ?? '#465B8B',
      icon: (json['icon'] as String?) ?? 'savings',
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      estimatedCompletionDate: json['estimated_completion_date'] as String?,
      deposits: rawDeposits
          .map((e) => SavingsDepositEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class DebtEntity {
  const DebtEntity({
    required this.id,
    required this.type,
    required this.partyName,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.note,
  });

  final int id;
  final String type; // 'debt'|'receivable'
  final String partyName;
  final int amount;
  final String dueDate;
  final String status; // 'unpaid'|'paid'
  final String? note;

  bool get isPaid => status == 'paid';

  factory DebtEntity.fromJson(Map<String, dynamic> json) {
    return DebtEntity(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      partyName: json['party_name'] as String,
      amount: (json['amount'] as num).toInt(),
      dueDate: _dateOnly(json['due_date'] as String),
      status: json['status'] as String,
      note: json['note'] as String?,
    );
  }
}

class BillReminderEntity {
  const BillReminderEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    this.categoryId,
    required this.isRecurringMonthly,
    required this.remindDaysBefore,
    required this.status,
    this.category,
  });

  final int id;
  final String title;
  final int amount;
  final String dueDate;
  final int? categoryId;
  final bool isRecurringMonthly;
  final int remindDaysBefore;
  final String status; // 'pending'|'paid'
  final CategoryEntity? category;

  bool get isPaid => status == 'paid';

  factory BillReminderEntity.fromJson(Map<String, dynamic> json) {
    return BillReminderEntity(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      amount: (json['amount'] as num).toInt(),
      dueDate: _dateOnly(json['due_date'] as String),
      categoryId: (json['category_id'] as num?)?.toInt(),
      isRecurringMonthly: (json['is_recurring_monthly'] as bool?) ?? false,
      remindDaysBefore: (json['remind_days_before'] as num?)?.toInt() ?? 3,
      status: json['status'] as String,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }
}

String _dateOnly(String raw) => raw.length >= 10 ? raw.substring(0, 10) : raw;
