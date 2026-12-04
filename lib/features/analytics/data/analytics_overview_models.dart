class CashflowProjectionEntity {
  const CashflowProjectionEntity({
    required this.remainingDays,
    required this.currentBalance,
    required this.expectedRemainingIncome,
    required this.expectedRemainingRecurringExpense,
    required this.dailyVariableAvg,
    required this.estimatedVariableExpense,
    required this.projectedEndBalance,
    required this.status,
    required this.message,
  });

  final int remainingDays;
  final int currentBalance;
  final int expectedRemainingIncome;
  final int expectedRemainingRecurringExpense;
  final int dailyVariableAvg;
  final int estimatedVariableExpense;
  final int projectedEndBalance;
  final String status; // 'surplus' | 'tight' | 'deficit'
  final String message;

  factory CashflowProjectionEntity.fromJson(Map<String, dynamic> json) {
    return CashflowProjectionEntity(
      remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
      currentBalance: (json['current_balance'] as num?)?.toInt() ?? 0,
      expectedRemainingIncome:
          (json['expected_remaining_income'] as num?)?.toInt() ?? 0,
      expectedRemainingRecurringExpense:
          (json['expected_remaining_recurring_expense'] as num?)?.toInt() ?? 0,
      dailyVariableAvg: (json['daily_variable_avg'] as num?)?.toInt() ?? 0,
      estimatedVariableExpense:
          (json['estimated_variable_expense'] as num?)?.toInt() ?? 0,
      projectedEndBalance:
          (json['projected_end_of_month_balance'] as num?)?.toInt() ?? 0,
      status: (json['status'] as String?) ?? 'surplus',
      message: (json['message'] as String?) ?? '',
    );
  }
}

class AnomalyItemEntity {
  const AnomalyItemEntity({
    required this.transactionId,
    required this.transactionDate,
    this.note,
    required this.categoryName,
    required this.categoryColorHex,
    required this.amount,
    required this.categoryMean,
    required this.zScore,
    required this.percentAboveMean,
  });

  final int transactionId;
  final String transactionDate;
  final String? note;
  final String categoryName;
  final String categoryColorHex;
  final int amount;
  final int categoryMean;
  final double zScore;
  final double percentAboveMean;

  factory AnomalyItemEntity.fromJson(Map<String, dynamic> json) {
    return AnomalyItemEntity(
      transactionId: (json['transaction_id'] as num).toInt(),
      transactionDate: (json['transaction_date'] as String?) ?? '',
      note: json['note'] as String?,
      categoryName: (json['category_name'] as String?) ?? 'Kategori',
      categoryColorHex: (json['category_color_hex'] as String?) ?? '#B7102A',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      categoryMean: (json['category_mean'] as num?)?.toInt() ?? 0,
      zScore: (json['z_score'] as num?)?.toDouble() ?? 0.0,
      percentAboveMean:
          (json['percent_above_mean'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class AnomaliesSectionEntity {
  const AnomaliesSectionEntity({
    required this.eligibleCategoriesCount,
    required this.anomalies,
    this.message,
  });

  final int eligibleCategoriesCount;
  final List<AnomalyItemEntity> anomalies;
  final String? message;

  factory AnomaliesSectionEntity.fromJson(Map<String, dynamic> json) {
    final list = (json['anomalies'] as List<dynamic>?) ?? const [];
    return AnomaliesSectionEntity(
      eligibleCategoriesCount:
          (json['eligible_categories_count'] as num?)?.toInt() ?? 0,
      anomalies: list
          .map((e) => AnomalyItemEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );
  }
}

class SmallExpenseItemEntity {
  const SmallExpenseItemEntity({
    required this.label,
    required this.categoryName,
    required this.frequency,
    required this.averageAmount,
    required this.monthlyTotal,
    required this.projectedAnnualTotal,
  });

  final String label;
  final String categoryName;
  final int frequency;
  final int averageAmount;
  final int monthlyTotal;
  final int projectedAnnualTotal;

  factory SmallExpenseItemEntity.fromJson(Map<String, dynamic> json) {
    return SmallExpenseItemEntity(
      label: (json['label'] as String?) ?? '',
      categoryName: (json['category_name'] as String?) ?? '',
      frequency: (json['frequency'] as num?)?.toInt() ?? 0,
      averageAmount: (json['average_amount'] as num?)?.toInt() ?? 0,
      monthlyTotal: (json['monthly_total'] as num?)?.toInt() ?? 0,
      projectedAnnualTotal:
          (json['projected_annual_total'] as num?)?.toInt() ?? 0,
    );
  }
}

class SmallExpensesSectionEntity {
  const SmallExpensesSectionEntity({
    required this.insufficientData,
    required this.q1Threshold,
    required this.items,
    required this.monthlyGrandTotal,
    required this.annualProjectedGrandTotal,
    this.message,
  });

  final bool insufficientData;
  final int q1Threshold;
  final List<SmallExpenseItemEntity> items;
  final int monthlyGrandTotal;
  final int annualProjectedGrandTotal;
  final String? message;

  factory SmallExpensesSectionEntity.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>?) ?? const [];
    return SmallExpensesSectionEntity(
      insufficientData: (json['insufficient_data'] as bool?) ?? false,
      q1Threshold: (json['q1_threshold'] as num?)?.toInt() ?? 0,
      items: list
          .map(
            (e) => SmallExpenseItemEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      monthlyGrandTotal: (json['monthly_grand_total'] as num?)?.toInt() ?? 0,
      annualProjectedGrandTotal:
          (json['annual_projected_grand_total'] as num?)?.toInt() ?? 0,
      message: json['message'] as String?,
    );
  }
}

class SubscriptionCandidateEntity {
  const SubscriptionCandidateEntity({
    required this.signature,
    required this.title,
    required this.walletId,
    required this.categoryId,
    required this.categoryName,
    required this.estimatedAmount,
    required this.interval,
    required this.occurrences,
    required this.nextExpectedDate,
  });

  final String signature;
  final String title;
  final int walletId;
  final int categoryId;
  final String categoryName;
  final int estimatedAmount;
  final String interval; // 'weekly' | 'monthly'
  final int occurrences;
  final String nextExpectedDate;

  factory SubscriptionCandidateEntity.fromJson(Map<String, dynamic> json) {
    return SubscriptionCandidateEntity(
      signature: (json['signature'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      walletId: (json['wallet_id'] as num?)?.toInt() ?? 0,
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      categoryName: (json['category_name'] as String?) ?? '',
      estimatedAmount: (json['estimated_amount'] as num?)?.toInt() ?? 0,
      interval: (json['interval'] as String?) ?? 'monthly',
      occurrences: (json['occurrences'] as num?)?.toInt() ?? 0,
      nextExpectedDate: (json['next_expected_date'] as String?) ?? '',
    );
  }
}

class SubscriptionsSectionEntity {
  const SubscriptionsSectionEntity({
    required this.activeMonthlyCost,
    required this.totalEstimatedMonthlyCost,
    required this.candidates,
    this.message,
  });

  final int activeMonthlyCost;
  final int totalEstimatedMonthlyCost;
  final List<SubscriptionCandidateEntity> candidates;
  final String? message;

  factory SubscriptionsSectionEntity.fromJson(Map<String, dynamic> json) {
    final list = (json['candidates'] as List<dynamic>?) ?? const [];
    return SubscriptionsSectionEntity(
      activeMonthlyCost:
          (json['active_monthly_subscription_cost'] as num?)?.toInt() ?? 0,
      totalEstimatedMonthlyCost:
          (json['total_estimated_monthly_subscription_cost'] as num?)
                  ?.toInt() ??
              0,
      candidates: list
          .map(
            (e) => SubscriptionCandidateEntity.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
      message: json['message'] as String?,
    );
  }
}

class HealthPillarEntity {
  const HealthPillarEntity({
    required this.key,
    required this.label,
    required this.score,
    required this.maxScore,
    required this.actualDisplay,
    required this.targetDisplay,
    this.note,
  });

  final String key;
  final String label;
  final double score;
  final int maxScore;
  final String actualDisplay;
  final String targetDisplay;
  final String? note;

  factory HealthPillarEntity.fromJson(Map<String, dynamic> json) {
    return HealthPillarEntity(
      key: (json['key'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      maxScore: (json['max_score'] as num?)?.toInt() ?? 25,
      actualDisplay: (json['actual_display'] as String?) ?? '',
      targetDisplay: (json['target_display'] as String?) ?? '',
      note: json['note'] as String?,
    );
  }
}

class HealthScoreEntity {
  const HealthScoreEntity({
    required this.totalScore,
    required this.predicate,
    required this.emergencyFundMonths,
    required this.pillars,
    required this.factorsBoosting,
    required this.factorsDragging,
  });

  final int totalScore;
  final String predicate;
  final double emergencyFundMonths;
  final List<HealthPillarEntity> pillars;
  final List<String> factorsBoosting;
  final List<String> factorsDragging;

  factory HealthScoreEntity.fromJson(Map<String, dynamic> json) {
    final ratios = (json['ratios'] as Map<String, dynamic>?) ?? const {};
    final pillarsJson = (json['pillars'] as List<dynamic>?) ?? const [];
    final boosting = (json['factors_boosting'] as List<dynamic>?) ?? const [];
    final dragging = (json['factors_dragging'] as List<dynamic>?) ?? const [];

    return HealthScoreEntity(
      totalScore: (json['total_score'] as num?)?.toInt() ?? 0,
      predicate: (json['predicate'] as String?) ?? 'Cukup',
      emergencyFundMonths:
          (ratios['emergency_fund_months'] as num?)?.toDouble() ?? 0.0,
      pillars: pillarsJson
          .map((e) => HealthPillarEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      factorsBoosting: boosting.map((e) => e.toString()).toList(),
      factorsDragging: dragging.map((e) => e.toString()).toList(),
    );
  }
}

class InsightItemEntity {
  const InsightItemEntity({
    required this.code,
    required this.severity,
    required this.title,
    required this.message,
    required this.relatedMetric,
  });

  final String code;
  final String severity; // 'positive'|'info'|'warning'|'critical'
  final String title;
  final String message;
  final String relatedMetric;

  factory InsightItemEntity.fromJson(Map<String, dynamic> json) {
    return InsightItemEntity(
      code: (json['code'] as String?) ?? '',
      severity: (json['severity'] as String?) ?? 'info',
      title: (json['title'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      relatedMetric: (json['related_metric'] as String?) ?? '',
    );
  }
}

class AnalyticsOverviewPayload {
  const AnalyticsOverviewPayload({
    required this.cashflowProjection,
    required this.anomalies,
    required this.smallExpenses,
    required this.subscriptions,
    required this.healthScore,
    required this.insights,
  });

  final CashflowProjectionEntity cashflowProjection;
  final AnomaliesSectionEntity anomalies;
  final SmallExpensesSectionEntity smallExpenses;
  final SubscriptionsSectionEntity subscriptions;
  final HealthScoreEntity healthScore;
  final List<InsightItemEntity> insights;

  factory AnalyticsOverviewPayload.fromJson(Map<String, dynamic> json) {
    final insightsJson = (json['insights'] as List<dynamic>?) ?? const [];
    return AnalyticsOverviewPayload(
      cashflowProjection: CashflowProjectionEntity.fromJson(
        (json['cashflow_projection'] as Map<String, dynamic>?) ?? const {},
      ),
      anomalies: AnomaliesSectionEntity.fromJson(
        (json['anomalies'] as Map<String, dynamic>?) ?? const {},
      ),
      smallExpenses: SmallExpensesSectionEntity.fromJson(
        (json['small_expenses'] as Map<String, dynamic>?) ?? const {},
      ),
      subscriptions: SubscriptionsSectionEntity.fromJson(
        (json['subscriptions'] as Map<String, dynamic>?) ?? const {},
      ),
      healthScore: HealthScoreEntity.fromJson(
        (json['health_score'] as Map<String, dynamic>?) ?? const {},
      ),
      insights: insightsJson
          .map((e) => InsightItemEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
