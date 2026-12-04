import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_mobile_flutter/core/theme/bauhaus_theme.dart';
import 'package:finance_mobile_flutter/core/utils/idr_formatter.dart';
import 'package:finance_mobile_flutter/features/auth/domain/entities/auth_entities.dart';
import 'package:finance_mobile_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:finance_mobile_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_overview_models.dart';
import 'package:finance_mobile_flutter/features/analytics/data/analytics_repository.dart';
import 'package:finance_mobile_flutter/features/analytics/data/heatmap_models.dart';
import 'package:finance_mobile_flutter/features/analytics/data/heatmap_repository.dart';
import 'package:finance_mobile_flutter/features/auth/presentation/login_screen.dart';
import 'package:finance_mobile_flutter/features/dashboard/data/dashboard_models.dart';
import 'package:finance_mobile_flutter/features/dashboard/presentation/dashboard_provider.dart';
import 'package:finance_mobile_flutter/features/notifications/presentation/notifications_provider.dart';
import 'package:finance_mobile_flutter/features/planning/data/planning_models.dart';
import 'package:finance_mobile_flutter/features/planning/presentation/planning_providers.dart';
import 'package:finance_mobile_flutter/features/reports/data/report_repository.dart';
import 'package:finance_mobile_flutter/features/shell/presentation/main_shell_screen.dart';
import 'package:finance_mobile_flutter/features/transactions/domain/entities/transaction_entity.dart';
import 'package:finance_mobile_flutter/features/transactions/presentation/transactions_provider.dart';

class _EmptyTransactionsController extends TransactionsController {
  @override
  Future<TransactionFeedResult> build() async => const TransactionFeedResult(
        transactions: [],
        summary: TransactionSummaryEntity.empty,
        wallets: [],
        fromCache: false,
      );
}

class _EmptyNotificationsController extends NotificationsController {
  @override
  Future<NotificationsFeed> build() async => NotificationsFeed.empty;
}

class _EmptyBudgetsController extends BudgetsController {
  @override
  Future<List<BudgetEntity>> build() async => const [];
}

class _EmptyRecurringController extends RecurringController {
  @override
  Future<List<RecurringTransactionEntity>> build() async => const [];
}

class _EmptySavingsController extends SavingsGoalsController {
  @override
  Future<List<SavingsGoalEntity>> build() async => const [];
}

class _EmptyDebtsController extends DebtsController {
  @override
  Future<List<DebtEntity>> build() async => const [];
}

class _EmptyBillsController extends BillsController {
  @override
  Future<List<BillReminderEntity>> build() async => const [];
}

class _EmptyDashboardController extends DashboardController {
  @override
  Future<DashboardPayload?> build() async => null;
}

class _EmptyAnalyticsController extends AnalyticsOverviewController {
  @override
  Future<AnalyticsOverviewPayload?> build() async => null;
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.session);

  final AuthSessionEntity? session;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    return session!;
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSessionEntity?> restoreSession() async => session;

  @override
  Future<void> updateFcmToken(String fcmToken) async {}
}

void main() {
  test('IdrFormatter formats rupiah integers without decimals', () {
    expect(IdrFormatter.format(0), 'Rp 0');
    expect(IdrFormatter.format(50000), 'Rp 50.000');
    expect(IdrFormatter.format(1500000), 'Rp 1.500.000');
    expect(IdrFormatter.format(-124000), '-Rp 124.000');
  });

  testWidgets('LoginScreen has no register button and renders Bauhaus access form', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository(null)),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          darkTheme: BauhausTheme.dark,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SIGN IN'), findsOneWidget);
    expect(find.text('MEMBER ACCESS'), findsOneWidget);
    expect(find.text('CREATE ACCOUNT'), findsNothing);
    expect(find.textContaining('DAFTAR'), findsNothing);
  });

  testWidgets('MainShellScreen renders Bank and Tunai wallets formatted in Rp 0', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const demoSession = AuthSessionEntity(
      user: UserEntity(
        id: 2,
        name: 'Clara Vance',
        email: 'user@bauhausfin.test',
        role: 'user',
        isActive: true,
      ),
      wallets: [
        WalletEntity(
          id: 1,
          userId: 2,
          name: 'Bank',
          type: 'bank',
          initialBalance: 0,
          currentBalance: 0,
        ),
        WalletEntity(
          id: 2,
          userId: 2,
          name: 'Tunai',
          type: 'cash',
          initialBalance: 0,
          currentBalance: 0,
        ),
      ],
      categories: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository(demoSession)),
          transactionsControllerProvider.overrideWith(_EmptyTransactionsController.new),
          notificationsControllerProvider.overrideWith(_EmptyNotificationsController.new),
          budgetsControllerProvider.overrideWith(_EmptyBudgetsController.new),
          recurringControllerProvider.overrideWith(_EmptyRecurringController.new),
          savingsGoalsControllerProvider.overrideWith(_EmptySavingsController.new),
          debtsControllerProvider.overrideWith(_EmptyDebtsController.new),
          billsControllerProvider.overrideWith(_EmptyBillsController.new),
          dashboardControllerProvider.overrideWith(_EmptyDashboardController.new),
          analyticsOverviewControllerProvider.overrideWith(_EmptyAnalyticsController.new),
          monthlyReportProvider.overrideWith((ref) async => null),
          yearlyReportProvider.overrideWith((ref) async => null),
          heatmapProvider.overrideWith((ref) async => const CalendarHeatmapPayload(
                month: 12,
                year: 2026,
                firstWeekday: 2,
                totalExpense: 0,
                days: [],
                weekdayPatterns: [],
                weekdayAvg: 0,
                weekendAvg: 0,
                earlyPhase: MonthPhaseEntity(label: 'Awal', totalAmount: 0, percentage: 0),
                midPhase: MonthPhaseEntity(label: 'Tengah', totalAmount: 0, percentage: 0),
                latePhase: MonthPhaseEntity(label: 'Akhir', totalAmount: 0, percentage: 0),
              )),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          darkTheme: BauhausTheme.dark,
          home: const MainShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BANK'), findsOneWidget);
    expect(find.text('TUNAI'), findsOneWidget);
    expect(find.text('Rp 0'), findsAtLeastNWidgets(3));

    // Switch to Pengaturan tab & toggle Light/Dark Mode
    await tester.tap(find.text('ATUR'));
    await tester.pumpAndSettle();

    expect(find.text('Bauhaus Light Mode Aktif'), findsOneWidget);
    await tester.tap(find.text('MODE TAMPILAN (LIGHT / DARK)'));
    await tester.pumpAndSettle();
    expect(find.text('Bauhaus Dark Mode Aktif'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('SIGN OUT'), 200);
    expect(find.text('SIGN OUT'), findsOneWidget);
  });
}
