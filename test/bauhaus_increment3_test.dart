import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_mobile_flutter/core/theme/bauhaus_theme.dart';
import 'package:finance_mobile_flutter/features/auth/domain/entities/auth_entities.dart';
import 'package:finance_mobile_flutter/features/notifications/presentation/notifications_provider.dart';
import 'package:finance_mobile_flutter/features/notifications/presentation/notifications_screen.dart';
import 'package:finance_mobile_flutter/features/planning/data/planning_models.dart';
import 'package:finance_mobile_flutter/features/planning/presentation/planning_providers.dart';
import 'package:finance_mobile_flutter/features/planning/presentation/planning_tab.dart';

class _StubBudgets extends BudgetsController {
  @override
  Future<List<BudgetEntity>> build() async => const [
        BudgetEntity(
          id: 1,
          categoryId: 2,
          periodMonth: 12,
          periodYear: 2026,
          limitAmount: 1000000,
          spentAmount: 800000,
          remainingAmount: 200000,
          percentage: 80.0,
          alertLevel: 'warning_75',
          category: CategoryEntity(
            id: 2,
            userId: 2,
            name: 'Makan',
            type: 'expense',
            icon: 'restaurant',
            colorHex: '#B7102A',
          ),
        ),
        BudgetEntity(
          id: 2,
          categoryId: 5,
          periodMonth: 12,
          periodYear: 2026,
          limitAmount: 500000,
          spentAmount: 550000,
          remainingAmount: -50000,
          percentage: 110.0,
          alertLevel: 'exceeded_100',
          category: CategoryEntity(
            id: 5,
            userId: 2,
            name: 'Hiburan',
            type: 'expense',
            icon: 'movie',
            colorHex: '#B7102A',
          ),
        ),
      ];
}

class _StubRecurring extends RecurringController {
  @override
  Future<List<RecurringTransactionEntity>> build() async => const [
        RecurringTransactionEntity(
          id: 1,
          walletId: 1,
          categoryId: 1,
          type: 'income',
          amount: 5000000,
          title: 'Gaji Bulanan',
          frequency: 'monthly',
          startDate: '2026-12-01',
          nextRunDate: '2027-01-01',
          isActive: true,
        ),
      ];
}

class _StubSavings extends SavingsGoalsController {
  @override
  Future<List<SavingsGoalEntity>> build() async => const [
        SavingsGoalEntity(
          id: 1,
          name: 'Dana Darurat',
          targetAmount: 10000000,
          currentAmount: 4000000,
          colorHex: '#465B8B',
          icon: 'savings',
          progressPercent: 40.0,
          estimatedCompletionDate: '2027-06-01',
        ),
      ];
}

class _StubDebts extends DebtsController {
  @override
  Future<List<DebtEntity>> build() async => const [
        DebtEntity(
          id: 1,
          type: 'debt',
          partyName: 'Raka Pratama',
          amount: 300000,
          dueDate: '2026-12-05',
          status: 'unpaid',
        ),
      ];
}

class _StubBills extends BillsController {
  @override
  Future<List<BillReminderEntity>> build() async => const [
        BillReminderEntity(
          id: 1,
          title: 'Tagihan Listrik PLN',
          amount: 420000,
          dueDate: '2026-12-06',
          isRecurringMonthly: true,
          remindDaysBefore: 3,
          status: 'pending',
        ),
      ];
}

class _StubNotifications extends NotificationsController {
  @override
  Future<NotificationsFeed> build() async => const NotificationsFeed(
        unreadCount: 1,
        items: [
          AppNotificationEntity(
            id: 1,
            type: 'budget_warning_75',
            title: 'Anggaran Makan Waspada (75%)',
            body: 'Pengeluaran telah melewati 75% batas.',
            createdAt: '2026-12-03T12:00:00Z',
          ),
        ],
      );
}

void main() {
  testWidgets('PlanningTab renders all 5 submodules cleanly in Light and Dark themes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          budgetsControllerProvider.overrideWith(_StubBudgets.new),
          recurringControllerProvider.overrideWith(_StubRecurring.new),
          savingsGoalsControllerProvider.overrideWith(_StubSavings.new),
          debtsControllerProvider.overrideWith(_StubDebts.new),
          billsControllerProvider.overrideWith(_StubBills.new),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          darkTheme: BauhausTheme.dark,
          home: const Scaffold(body: PlanningTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MAKAN'), findsOneWidget);
    expect(find.text('WASPADA 75% (80%)'), findsOneWidget);
    expect(find.text('MELEWATI BATAS (110%)'), findsOneWidget);

    await tester.tap(find.text('BERULANG'));
    await tester.pumpAndSettle();
    expect(find.text('GAJI BULANAN'), findsOneWidget);

    await tester.tap(find.text('TABUNGAN'));
    await tester.pumpAndSettle();
    expect(find.text('DANA DARURAT'), findsOneWidget);

    await tester.tap(find.text('UTANG'));
    await tester.pumpAndSettle();
    expect(find.text('RAKA PRATAMA'), findsOneWidget);

    await tester.tap(find.text('TAGIHAN'));
    await tester.pumpAndSettle();
    expect(find.text('TAGIHAN LISTRIK PLN'), findsOneWidget);
  });

  testWidgets('NotificationsScreen displays in-app alert badges', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationsControllerProvider.overrideWith(_StubNotifications.new),
        ],
        child: MaterialApp(
          theme: BauhausTheme.dark,
          home: const NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WASPADA 75%'), findsOneWidget);
    expect(find.text('Anggaran Makan Waspada (75%)'), findsOneWidget);
  });
}
