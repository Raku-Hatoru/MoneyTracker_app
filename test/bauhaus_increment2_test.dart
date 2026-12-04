import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_mobile_flutter/core/theme/bauhaus_theme.dart';
import 'package:finance_mobile_flutter/core/utils/idr_formatter.dart';
import 'package:finance_mobile_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:finance_mobile_flutter/features/auth/domain/entities/auth_entities.dart';
import 'package:finance_mobile_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:finance_mobile_flutter/features/categories/presentation/categories_provider.dart';
import 'package:finance_mobile_flutter/features/transactions/domain/entities/transaction_entity.dart';
import 'package:finance_mobile_flutter/features/transactions/presentation/quick_add_transaction_sheet.dart';
import 'package:finance_mobile_flutter/features/transactions/presentation/transactions_provider.dart';
import 'package:finance_mobile_flutter/features/transactions/presentation/transactions_tab.dart';
import 'package:finance_mobile_flutter/features/wallets/presentation/wallets_provider.dart';

class _StubAuthRepo implements AuthRepository {
  _StubAuthRepo(this.session);
  final AuthSessionEntity session;

  @override
  Future<AuthSessionEntity> login({required String email, required String password}) async => session;

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSessionEntity?> restoreSession() async => session;

  @override
  Future<void> updateFcmToken(String fcmToken) async {}
}

class _StubCategoriesController extends CategoriesController {
  _StubCategoriesController(this.items);
  final List<CategoryEntity> items;

  @override
  Future<List<CategoryEntity>> build() async => items;
}

class _StubTransactionsController extends TransactionsController {
  _StubTransactionsController(this.feed);
  final TransactionFeedResult feed;

  @override
  Future<TransactionFeedResult> build() async => feed;
}

void main() {
  test('IdrFormatter parses and formats thousands without decimals', () {
    expect(IdrFormatter.formatNumberOnly(50000), '50.000');
    expect(IdrFormatter.parseDigits('Rp 125.000'), 125000);
  });

  testWidgets('QuickAddTransactionSheet renders 3-4 tap quick form and expandable details', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const session = AuthSessionEntity(
      user: UserEntity(
        id: 2,
        name: 'Clara Vance',
        email: 'user@bauhausfin.test',
        role: 'user',
        isActive: true,
      ),
      wallets: [
        WalletEntity(id: 1, userId: 2, name: 'Bank', type: 'bank', initialBalance: 0, currentBalance: 4500000),
        WalletEntity(id: 2, userId: 2, name: 'Tunai', type: 'cash', initialBalance: 0, currentBalance: 455000),
      ],
      categories: [
        CategoryEntity(id: 1, userId: 2, name: 'Makan', type: 'expense', icon: 'restaurant', colorHex: '#B7102A'),
        CategoryEntity(id: 2, userId: 2, parentId: 1, name: 'Kopi', type: 'expense', icon: 'local_cafe', colorHex: '#B7102A'),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_StubAuthRepo(session)),
          walletsProvider.overrideWith(() => _StubWalletsNotifier(session.wallets)),
          categoriesControllerProvider.overrideWith(() => _StubCategoriesController(session.categories)),
          tagsProvider.overrideWith((ref) async => const [TagEntity(id: 1, userId: 2, name: 'kopi')]),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          home: const Scaffold(body: QuickAddTransactionSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KELUAR'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
    expect(find.text('TRANSFER'), findsOneWidget);
    expect(find.text('SIMPAN TRANSAKSI'), findsOneWidget);
    expect(find.text('CATATAN SINGKAT'), findsNothing);

    await tester.ensureVisible(find.text('DETAIL TAMBAHAN (SUBKATEGORI, TAG, STRUK)'));
    await tester.tap(find.text('DETAIL TAMBAHAN (SUBKATEGORI, TAG, STRUK)'));
    await tester.pumpAndSettle();

    expect(find.text('CATATAN SINGKAT'), findsOneWidget);
    expect(find.text('KOPI'), findsOneWidget);
  });

  testWidgets('TransactionsTab renders grouped transactions and search/filter controls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const session = AuthSessionEntity(
      user: UserEntity(id: 2, name: 'Clara', email: 'user@bauhausfin.test', role: 'user', isActive: true),
      wallets: [
        WalletEntity(id: 1, userId: 2, name: 'Bank', type: 'bank', initialBalance: 0, currentBalance: 4500000),
      ],
      categories: [],
    );

    const feed = TransactionFeedResult(
      transactions: [
        TransactionEntity(
          id: 1,
          userId: 2,
          walletId: 1,
          type: 'expense',
          amount: 45000,
          transactionDate: '2026-12-03',
          note: 'Kopi pagi',
          wallet: WalletEntity(id: 1, userId: 2, name: 'Tunai', type: 'cash', initialBalance: 0, currentBalance: 455000),
          category: CategoryEntity(id: 1, userId: 2, name: 'Makan', type: 'expense', icon: 'restaurant', colorHex: '#B7102A'),
        ),
      ],
      summary: TransactionSummaryEntity(totalIncome: 5000000, totalExpense: 45000, netCashflow: 4955000),
      wallets: [],
      fromCache: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_StubAuthRepo(session)),
          transactionsControllerProvider.overrideWith(() => _StubTransactionsController(feed)),
        ],
        child: MaterialApp(
          theme: BauhausTheme.light,
          home: const Scaffold(body: TransactionsTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NET LEDGER (NON-TRANSFER)'), findsOneWidget);
    expect(find.text('Kopi pagi'), findsOneWidget);
    expect(find.text('FILTER'), findsOneWidget);
  });
}

class _StubWalletsNotifier extends WalletsNotifier {
  _StubWalletsNotifier(this.initial);
  final List<WalletEntity> initial;

  @override
  List<WalletEntity> build() => initial;
}
