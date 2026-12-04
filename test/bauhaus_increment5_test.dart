import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_mobile_flutter/core/theme/bauhaus_theme.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_overview_models.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_repository.dart';
import 'package:finance_mobile_flutter/features/analytics/presentation/analytics_overview_screen.dart';

class _StubAnalyticsController extends AnalyticsOverviewController {
  _StubAnalyticsController(this.payload);
  final AnalyticsOverviewPayload payload;

  @override
  Future<AnalyticsOverviewPayload?> build() async => payload;
}

void main() {
  testWidgets('AnalyticsOverviewScreen renders all 6 smart analytics modules cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const payload = AnalyticsOverviewPayload(
      cashflowProjection: CashflowProjectionEntity(
        remainingDays: 10,
        currentBalance: 9999000,
        expectedRemainingIncome: 0,
        expectedRemainingRecurringExpense: 350000,
        dailyVariableAvg: 50000,
        estimatedVariableExpense: 500000,
        projectedEndBalance: 9149000,
        status: 'surplus',
        message: 'Proyeksi arus kas akhir bulan berada pada posisi surplus yang aman.',
      ),
      anomalies: AnomaliesSectionEntity(
        eligibleCategoriesCount: 1,
        anomalies: [
          AnomalyItemEntity(
            transactionId: 10,
            transactionDate: '2026-12-03',
            note: 'Traktiran tim studio',
            categoryName: 'Makan',
            categoryColorHex: '#B7102A',
            amount: 650000,
            categoryMean: 99000,
            zScore: 2.95,
            percentAboveMean: 556.6,
          ),
        ],
      ),
      smallExpenses: SmallExpensesSectionEntity(
        insufficientData: false,
        q1Threshold: 38000,
        items: [
          SmallExpenseItemEntity(
            label: 'Parkir motor',
            categoryName: 'Transportasi',
            frequency: 4,
            averageAmount: 5000,
            monthlyTotal: 20000,
            projectedAnnualTotal: 240000,
          ),
        ],
        monthlyGrandTotal: 20000,
        annualProjectedGrandTotal: 240000,
      ),
      subscriptions: SubscriptionsSectionEntity(
        activeMonthlyCost: 350000,
        totalEstimatedMonthlyCost: 449000,
        candidates: [
          SubscriptionCandidateEntity(
            signature: '4|cloud storage pro',
            title: 'Cloud Storage Pro',
            walletId: 1,
            categoryId: 4,
            categoryName: 'Tagihan',
            estimatedAmount: 99000,
            interval: 'monthly',
            occurrences: 3,
            nextExpectedDate: '2027-01-02',
          ),
        ],
      ),
      healthScore: HealthScoreEntity(
        totalScore: 84,
        predicate: 'Sangat Sehat',
        emergencyFundMonths: 6.2,
        pillars: [
          HealthPillarEntity(
            key: 'savings_rate',
            label: 'Tingkat Tabungan',
            score: 30,
            maxScore: 30,
            actualDisplay: '62.0%',
            targetDisplay: '>= 20%',
          ),
        ],
        factorsBoosting: ['Tingkat tabungan 62% melampaui target.'],
        factorsDragging: [],
      ),
      insights: [
        InsightItemEntity(
          code: 'zscore_anomaly',
          severity: 'critical',
          title: 'Anomali Pengeluaran Makan',
          message: 'Transaksi Rp 650.000 melebihi rata-rata.',
          relatedMetric: 'Z=2.95',
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          analyticsOverviewControllerProvider
              .overrideWith(() => _StubAnalyticsController(payload)),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          darkTheme: BauhausTheme.dark,
          home: const Scaffold(body: AnalyticsOverviewScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('84'), findsOneWidget);
    expect(find.text('SANGAT SEHAT'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('DETEKSI ANOMALI Z-SCORE (#12)'), 300);
    expect(find.text('DETEKSI ANOMALI Z-SCORE (#12)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('JADIKAN BERULANG'), 300);
    expect(find.text('JADIKAN BERULANG'), findsOneWidget);
    expect(find.text('ABAIKAN'), findsOneWidget);
  });
}
