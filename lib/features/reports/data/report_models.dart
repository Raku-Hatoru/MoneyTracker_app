import '../../transactions/data/models/transaction_models.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

class DeltaMetricEntity {
  const DeltaMetricEntity({
    required this.current,
    required this.previous,
    required this.deltaAmount,
    this.deltaPercent,
  });

  final int current;
  final int previous;
  final int deltaAmount;
  final double? deltaPercent;

  factory DeltaMetricEntity.fromJson(Map<String, dynamic> json) {
    return DeltaMetricEntity(
      current: (json['current'] as num?)?.toInt() ?? 0,
      previous: (json['previous'] as num?)?.toInt() ?? 0,
      deltaAmount: (json['delta_amount'] as num?)?.toInt() ?? 0,
      deltaPercent: (json['delta_percent'] as num?)?.toDouble(),
    );
  }
}

class TopCategoryDeltaEntity {
  const TopCategoryDeltaEntity({
    required this.name,
    required this.colorHex,
    required this.amount,
    required this.previousAmount,
    required this.deltaAmount,
    this.deltaPercent,
  });

  final String name;
  final String colorHex;
  final int amount;
  final int previousAmount;
  final int deltaAmount;
  final double? deltaPercent;

  factory TopCategoryDeltaEntity.fromJson(Map<String, dynamic> json) {
    return TopCategoryDeltaEntity(
      name: (json['name'] as String?) ?? 'Lainnya',
      colorHex: (json['color_hex'] as String?) ?? '#1C1B1B',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      previousAmount: (json['previous_amount'] as num?)?.toInt() ?? 0,
      deltaAmount: (json['delta_amount'] as num?)?.toInt() ?? 0,
      deltaPercent: (json['delta_percent'] as num?)?.toDouble(),
    );
  }
}

class MonthlyBreakdownPoint {
  const MonthlyBreakdownPoint({
    required this.month,
    required this.label,
    required this.income,
    required this.expense,
    required this.net,
  });

  final int month;
  final String label;
  final int income;
  final int expense;
  final int net;

  factory MonthlyBreakdownPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyBreakdownPoint(
      month: (json['month'] as num).toInt(),
      label: (json['label'] as String?) ?? '',
      income: (json['income'] as num?)?.toInt() ?? 0,
      expense: (json['expense'] as num?)?.toInt() ?? 0,
      net: (json['net'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReportPayload {
  const ReportPayload({
    required this.type,
    required this.label,
    required this.previousLabel,
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
    required this.savingsRatePercent,
    required this.incomeDelta,
    required this.expenseDelta,
    required this.netDelta,
    required this.topCategories,
    required this.topTransactions,
    this.monthlyBreakdown = const [],
    this.mostWastefulMonth,
    this.mostThriftyMonth,
  });

  final String type; // 'monthly' | 'yearly'
  final String label;
  final String previousLabel;
  final int totalIncome;
  final int totalExpense;
  final int netCashflow;
  final double savingsRatePercent;
  final DeltaMetricEntity incomeDelta;
  final DeltaMetricEntity expenseDelta;
  final DeltaMetricEntity netDelta;
  final List<TopCategoryDeltaEntity> topCategories;
  final List<TransactionEntity> topTransactions;
  final List<MonthlyBreakdownPoint> monthlyBreakdown;
  final MonthlyBreakdownPoint? mostWastefulMonth;
  final MonthlyBreakdownPoint? mostThriftyMonth;

  factory ReportPayload.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map<String, dynamic>?) ?? const {};
    final summary = (json['summary'] as Map<String, dynamic>?) ?? const {};
    final comp = (json['comparison'] as Map<String, dynamic>?) ?? const {};
    final topCats = (json['top_categories'] as List<dynamic>?) ?? const [];
    final topTxs = (json['top_transactions'] as List<dynamic>?) ?? const [];
    final breakdown =
        (json['monthly_breakdown'] as List<dynamic>?) ?? const [];

    return ReportPayload(
      type: (period['type'] as String?) ?? 'monthly',
      label: (period['label'] as String?) ?? '',
      previousLabel: (period['previous_label'] as String?) ?? '',
      totalIncome: (summary['total_income'] as num?)?.toInt() ?? 0,
      totalExpense: (summary['total_expense'] as num?)?.toInt() ?? 0,
      netCashflow: (summary['net_cashflow'] as num?)?.toInt() ?? 0,
      savingsRatePercent:
          (summary['savings_rate_percent'] as num?)?.toDouble() ?? 0.0,
      incomeDelta: DeltaMetricEntity.fromJson(
        (comp['income'] as Map<String, dynamic>?) ?? const {},
      ),
      expenseDelta: DeltaMetricEntity.fromJson(
        (comp['expense'] as Map<String, dynamic>?) ?? const {},
      ),
      netDelta: DeltaMetricEntity.fromJson(
        (comp['net_cashflow'] as Map<String, dynamic>?) ?? const {},
      ),
      topCategories: topCats
          .map((e) => TopCategoryDeltaEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      topTransactions: topTxs
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      monthlyBreakdown: breakdown
          .map((e) => MonthlyBreakdownPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      mostWastefulMonth: json['most_wasteful_month'] is Map<String, dynamic>
          ? MonthlyBreakdownPoint.fromJson(
              json['most_wasteful_month'] as Map<String, dynamic>,
            )
          : null,
      mostThriftyMonth: json['most_thrifty_month'] is Map<String, dynamic>
          ? MonthlyBreakdownPoint.fromJson(
              json['most_thrifty_month'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}
