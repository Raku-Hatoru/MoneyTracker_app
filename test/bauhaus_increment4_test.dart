import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_mobile_flutter/core/theme/bauhaus_theme.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_overview_models.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_repository.dart';
import 'package:finance_mobile_flutter/features/analytics/data/heatmap_models.dart';
import 'package:finance_mobile_flutter/features/analytics/data/heatmap_repository.dart';
import 'package:finance_mobile_flutter/features/analytics/presentation/analytics_hub_tab.dart';
import 'package:finance_mobile_flutter/features/auth/domain/entities/auth_entities.dart';
import 'package:finance_mobile_flutter/features/dashboard/data/dashboard_models.dart';
import 'package:finance_mobile_flutter/features/dashboard/presentation/dashboard_provider.dart';
import 'package:finance_mobile_flutter/features/dashboard/presentation/dashboard_tab.dart';
import 'package:finance_mobile_flutter/features/reports/data/report_models.dart';
import 'package:finance_mobile_flutter/features/reports/data/report_repository.dart';
import 'package:finance_mobile_flutter/features/wallets/presentation/wallets_provider.dart';

class _StubDashboardController extends DashboardController {
  _StubDashboardController(this.payload);
  final DashboardPayload payload;

  @override
  Future<DashboardPayload?> build() async => payload;
}

class _StubWallets extends WalletsNotifier {
  _StubWallets(this.items);
  final List<WalletEntity> items;

  @override
  List<WalletEntity> build() => items;
}

class _EmptyAnalytics extends AnalyticsOverviewController {
  @override
  Future<AnalyticsOverviewPayload?> build() async => null;
}

void main() {
  testWidgets('DashboardTab renders 6-month trend and category donut without overflow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const session = AuthSessionEntity(
      user: UserEntity(id: 2, name: 'Clara', email: 'user@bauhausfin.test', role: 'user', isActive: true),
      wallets: [
        WalletEntity(id: 1, userId: 2, name: 'Bank', type: 'bank', initialBalance: 0, currentBalance: 4500000),
        WalletEntity(id: 2, userId: 2, name: 'Tunai', type: 'cash', initialBalance: 0, currentBalance: 455000),
      ],
      categories: [],
    );

    const payload = DashboardPayload(
      month: 12,
      year: 2026,
      totalBalance: 4955000,
      wallets: [],
      totalIncome: 5000000,
      totalExpense: 45000,
      netCashflow: 4955000,
      monthlyTrend: [
        TrendPointEntity(month: 7, year: 2026, label: 'Jul', income: 0, expense: 0),
        TrendPointEntity(month: 8, year: 2026, label: 'Agu', income: 0, expense: 0),
        TrendPointEntity(month: 9, year: 2026, label: 'Sep', income: 0, expense: 0),
        TrendPointEntity(month: 10, year: 2026, label: 'Okt', income: 0, expense: 0),
        TrendPointEntity(month: 11, year: 2026, label: 'Nov', income: 0, expense: 0),
        TrendPointEntity(month: 12, year: 2026, label: 'Des', income: 5000000, expense: 45000),
      ],
      categoryBreakdown: [
        CategoryShareEntity(name: 'Makan', colorHex: '#B7102A', icon: 'restaurant', amount: 45000, percentage: 100.0),
      ],
      criticalBudgets: [],
      upcomingBills: [],
      recentTransactions: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          walletsProvider.overrideWith(() => _StubWallets(session.wallets)),
          dashboardControllerProvider.overrideWith(() => _StubDashboardController(payload)),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          home: Scaffold(
            body: DashboardTab(
              session: session,
              onViewAllTransactions: () {},
              onOpenPlanning: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TREN 6 BULAN'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('PORSI PENGELUARAN KATEGORI'), 250);
    expect(find.text('PORSI PENGELUARAN KATEGORI'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('MAKAN (100%)'), 150);
    expect(find.text('MAKAN (100%)'), findsOneWidget);
  });

  testWidgets('AnalyticsHubTab renders Monthly/Yearly reports and Calendar Heatmap with tap drill-down', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const monthlyReport = ReportPayload(
      type: 'monthly',
      label: 'Des 2026',
      previousLabel: 'Nov 2026',
      totalIncome: 5000000,
      totalExpense: 45000,
      netCashflow: 4955000,
      savingsRatePercent: 99.1,
      incomeDelta: DeltaMetricEntity(current: 5000000, previous: 0, deltaAmount: 5000000, deltaPercent: null),
      expenseDelta: DeltaMetricEntity(current: 45000, previous: 0, deltaAmount: 45000, deltaPercent: null),
      netDelta: DeltaMetricEntity(current: 4955000, previous: 0, deltaAmount: 4955000, deltaPercent: null),
      topCategories: [],
      topTransactions: [],
    );

    const heatmap = CalendarHeatmapPayload(
      month: 12,
      year: 2026,
      firstWeekday: 2,
      totalExpense: 45000,
      days: [
        HeatmapDayEntity(date: '2026-12-01', day: 1, weekday: 2, amount: 0, count: 0, intensity: 0),
        HeatmapDayEntity(date: '2026-12-03', day: 3, weekday: 4, amount: 45000, count: 1, intensity: 4),
      ],
      weekdayPatterns: [
        WeekdayPatternEntity(dayOfWeek: 1, label: 'Sen', totalAmount: 0, averageAmount: 0),
        WeekdayPatternEntity(dayOfWeek: 4, label: 'Kam', totalAmount: 45000, averageAmount: 15000),
      ],
      highestSpendDay: WeekdayPatternEntity(dayOfWeek: 4, label: 'Kam', totalAmount: 45000, averageAmount: 15000),
      weekdayAvg: 15000,
      weekendAvg: 0,
      earlyPhase: MonthPhaseEntity(label: 'Awal (1-10)', totalAmount: 45000, percentage: 100),
      midPhase: MonthPhaseEntity(label: 'Tengah (11-20)', totalAmount: 0, percentage: 0),
      latePhase: MonthPhaseEntity(label: 'Akhir (21-31)', totalAmount: 0, percentage: 0),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          analyticsOverviewControllerProvider.overrideWith(_EmptyAnalytics.new),
          monthlyReportProvider.overrideWith((ref) async => monthlyReport),
          yearlyReportProvider.overrideWith((ref) async => monthlyReport),
          heatmapProvider.overrideWith((ref) async => heatmap),
          dayTransactionsProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: BauhausTheme.dark,
          home: const Scaffold(body: AnalyticsHubTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('LAPORAN'));
    await tester.pumpAndSettle();
    expect(find.text('ARUS KAS BERSIH'), findsOneWidget);
    expect(find.text('BARU'), findsNWidgets(2));

    await tester.tap(find.text('HEATMAP & POLA'));
    await tester.pumpAndSettle();

    expect(find.text('INTENSITAS HARIAN'), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();

    expect(find.text('PENGELUARAN TANGGAL 2026-12-03'), findsOneWidget);
  });
}
