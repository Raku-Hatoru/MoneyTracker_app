import '../../auth/data/models/auth_models.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../planning/data/planning_models.dart';
import '../../transactions/data/models/transaction_models.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

class TrendPointEntity {
  const TrendPointEntity({
    required this.month,
    required this.year,
    required this.label,
    required this.income,
    required this.expense,
  });

  final int month;
  final int year;
  final String label;
  final int income;
  final int expense;

  factory TrendPointEntity.fromJson(Map<String, dynamic> json) {
    return TrendPointEntity(
      month: (json['month'] as num).toInt(),
      year: (json['year'] as num).toInt(),
      label: (json['label'] as String?) ?? '',
      income: (json['income'] as num?)?.toInt() ?? 0,
      expense: (json['expense'] as num?)?.toInt() ?? 0,
    );
  }
}

class CategoryShareEntity {
  const CategoryShareEntity({
    this.categoryId,
    required this.name,
    required this.colorHex,
    required this.icon,
    required this.amount,
    required this.percentage,
  });

  final int? categoryId;
  final String name;
  final String colorHex;
  final String icon;
  final int amount;
  final double percentage;

  factory CategoryShareEntity.fromJson(Map<String, dynamic> json) {
    return CategoryShareEntity(
      categoryId: (json['category_id'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? 'Lainnya',
      colorHex: (json['color_hex'] as String?) ?? '#1C1B1B',
      icon: (json['icon'] as String?) ?? 'category',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DashboardPayload {
  const DashboardPayload({
    required this.month,
    required this.year,
    required this.totalBalance,
    required this.wallets,
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
    required this.monthlyTrend,
    required this.categoryBreakdown,
    required this.criticalBudgets,
    required this.upcomingBills,
    required this.recentTransactions,
  });

  final int month;
  final int year;
  final int totalBalance;
  final List<WalletEntity> wallets;
  final int totalIncome;
  final int totalExpense;
  final int netCashflow;
  final List<TrendPointEntity> monthlyTrend;
  final List<CategoryShareEntity> categoryBreakdown;
  final List<BudgetEntity> criticalBudgets;
  final List<BillReminderEntity> upcomingBills;
  final List<TransactionEntity> recentTransactions;

  factory DashboardPayload.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map<String, dynamic>?) ?? const {};
    final summary = (json['summary'] as Map<String, dynamic>?) ?? const {};
    final walletsJson = (json['wallets'] as List<dynamic>?) ?? const [];
    final trendJson = (json['monthly_trend'] as List<dynamic>?) ?? const [];
    final breakdownJson =
        (json['category_breakdown'] as List<dynamic>?) ?? const [];
    final budgetsJson =
        (json['critical_budgets'] as List<dynamic>?) ?? const [];
    final billsJson = (json['upcoming_bills'] as List<dynamic>?) ?? const [];
    final recentJson =
        (json['recent_transactions'] as List<dynamic>?) ?? const [];

    return DashboardPayload(
      month: (period['month'] as num?)?.toInt() ?? DateTime.now().month,
      year: (period['year'] as num?)?.toInt() ?? DateTime.now().year,
      totalBalance: (json['total_balance'] as num?)?.toInt() ?? 0,
      wallets: walletsJson
          .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalIncome: (summary['total_income'] as num?)?.toInt() ?? 0,
      totalExpense: (summary['total_expense'] as num?)?.toInt() ?? 0,
      netCashflow: (summary['net_cashflow'] as num?)?.toInt() ?? 0,
      monthlyTrend: trendJson
          .map((e) => TrendPointEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      categoryBreakdown: breakdownJson
          .map((e) => CategoryShareEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      criticalBudgets: budgetsJson
          .map((e) => BudgetEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      upcomingBills: billsJson
          .map((e) => BillReminderEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentTransactions: recentJson
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
