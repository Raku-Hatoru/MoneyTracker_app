class HeatmapDayEntity {
  const HeatmapDayEntity({
    required this.date,
    required this.day,
    required this.weekday,
    required this.amount,
    required this.count,
    required this.intensity,
  });

  final String date;
  final int day;
  final int weekday;
  final int amount;
  final int count;
  final int intensity; // 0..4

  factory HeatmapDayEntity.fromJson(Map<String, dynamic> json) {
    return HeatmapDayEntity(
      date: (json['date'] as String?) ?? '',
      day: (json['day'] as num).toInt(),
      weekday: (json['weekday'] as num).toInt(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      intensity: (json['intensity'] as num?)?.toInt() ?? 0,
    );
  }
}

class WeekdayPatternEntity {
  const WeekdayPatternEntity({
    required this.dayOfWeek,
    required this.label,
    required this.totalAmount,
    required this.averageAmount,
  });

  final int dayOfWeek;
  final String label;
  final int totalAmount;
  final int averageAmount;

  factory WeekdayPatternEntity.fromJson(Map<String, dynamic> json) {
    return WeekdayPatternEntity(
      dayOfWeek: (json['day_of_week'] as num).toInt(),
      label: (json['label'] as String?) ?? '',
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      averageAmount: (json['average_amount'] as num?)?.toInt() ?? 0,
    );
  }
}

class MonthPhaseEntity {
  const MonthPhaseEntity({
    required this.label,
    required this.totalAmount,
    required this.percentage,
  });

  final String label;
  final int totalAmount;
  final double percentage;

  factory MonthPhaseEntity.fromJson(Map<String, dynamic> json) {
    return MonthPhaseEntity(
      label: (json['label'] as String?) ?? '',
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class CalendarHeatmapPayload {
  const CalendarHeatmapPayload({
    required this.month,
    required this.year,
    required this.firstWeekday,
    required this.totalExpense,
    required this.days,
    required this.weekdayPatterns,
    this.highestSpendDay,
    required this.weekdayAvg,
    required this.weekendAvg,
    required this.earlyPhase,
    required this.midPhase,
    required this.latePhase,
  });

  final int month;
  final int year;
  final int firstWeekday; // 1=Mon..7=Sun
  final int totalExpense;
  final List<HeatmapDayEntity> days;
  final List<WeekdayPatternEntity> weekdayPatterns;
  final WeekdayPatternEntity? highestSpendDay;
  final int weekdayAvg;
  final int weekendAvg;
  final MonthPhaseEntity earlyPhase;
  final MonthPhaseEntity midPhase;
  final MonthPhaseEntity latePhase;

  factory CalendarHeatmapPayload.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map<String, dynamic>?) ?? const {};
    final daysJson = (json['days'] as List<dynamic>?) ?? const [];
    final patternsJson =
        (json['weekday_patterns'] as List<dynamic>?) ?? const [];
    final wkVsWe =
        (json['weekend_vs_weekday'] as Map<String, dynamic>?) ?? const {};
    final phases =
        (json['month_phases'] as Map<String, dynamic>?) ?? const {};

    return CalendarHeatmapPayload(
      month: (period['month'] as num?)?.toInt() ?? DateTime.now().month,
      year: (period['year'] as num?)?.toInt() ?? DateTime.now().year,
      firstWeekday: (period['first_weekday'] as num?)?.toInt() ?? 1,
      totalExpense: (json['total_expense'] as num?)?.toInt() ?? 0,
      days: daysJson
          .map((e) => HeatmapDayEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      weekdayPatterns: patternsJson
          .map((e) => WeekdayPatternEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      highestSpendDay: json['highest_spend_day'] is Map<String, dynamic>
          ? WeekdayPatternEntity.fromJson(
              json['highest_spend_day'] as Map<String, dynamic>,
            )
          : null,
      weekdayAvg: (wkVsWe['weekday_avg'] as num?)?.toInt() ?? 0,
      weekendAvg: (wkVsWe['weekend_avg'] as num?)?.toInt() ?? 0,
      earlyPhase: MonthPhaseEntity.fromJson(
        (phases['early'] as Map<String, dynamic>?) ?? const {},
      ),
      midPhase: MonthPhaseEntity.fromJson(
        (phases['mid'] as Map<String, dynamic>?) ?? const {},
      ),
      latePhase: MonthPhaseEntity.fromJson(
        (phases['late'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
