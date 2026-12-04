import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class CachedWallets extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // 'bank' | 'cash'
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  IntColumn get currentBalance => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedCategories extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  IntColumn get parentId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // 'income' | 'expense'
  TextColumn get icon => text()();
  TextColumn get colorHex => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedTags extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedTransactions extends Table {
  IntColumn get id => integer()();
  IntColumn get userId => integer()();
  IntColumn get walletId => integer()();
  IntColumn get destinationWalletId => integer().nullable()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get subcategoryId => integer().nullable()();
  TextColumn get type => text()(); // 'income' | 'expense' | 'transfer'
  IntColumn get amount => integer()();
  TextColumn get transactionDate => text()(); // 'YYYY-MM-DD'
  TextColumn get note => text().nullable()();
  TextColumn get receiptPath => text().nullable()();
  TextColumn get receiptUrl => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [CachedWallets, CachedCategories, CachedTags, CachedTransactions],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(cachedTags);
            await m.createTable(cachedTransactions);
          }
        },
      );

  Future<void> replaceUserCache({
    required List<CachedWalletsCompanion> wallets,
    required List<CachedCategoriesCompanion> categories,
  }) async {
    await transaction(() async {
      await delete(cachedWallets).go();
      await delete(cachedCategories).go();

      if (wallets.isNotEmpty) {
        await batch((b) => b.insertAll(cachedWallets, wallets));
      }
      if (categories.isNotEmpty) {
        await batch((b) => b.insertAll(cachedCategories, categories));
      }
    });
  }

  Future<void> replaceWallets(List<CachedWalletsCompanion> wallets) async {
    await transaction(() async {
      await delete(cachedWallets).go();
      if (wallets.isNotEmpty) {
        await batch((b) => b.insertAll(cachedWallets, wallets));
      }
    });
  }

  Future<void> replaceCategories(
    List<CachedCategoriesCompanion> categories,
  ) async {
    await transaction(() async {
      await delete(cachedCategories).go();
      if (categories.isNotEmpty) {
        await batch((b) => b.insertAll(cachedCategories, categories));
      }
    });
  }

  Future<void> replaceTags(List<CachedTagsCompanion> tags) async {
    await transaction(() async {
      await delete(cachedTags).go();
      if (tags.isNotEmpty) {
        await batch((b) => b.insertAll(cachedTags, tags));
      }
    });
  }

  Future<void> replaceTransactions(
    List<CachedTransactionsCompanion> items,
  ) async {
    await transaction(() async {
      await delete(cachedTransactions).go();
      if (items.isNotEmpty) {
        await batch((b) => b.insertAll(cachedTransactions, items));
      }
    });
  }

  Future<List<CachedWallet>> getAllWallets() {
    return (select(cachedWallets)
          ..orderBy([(t) => OrderingTerm(expression: t.type)]))
        .get();
  }

  Future<List<CachedCategory>> getAllCategories() {
    return (select(cachedCategories)
          ..orderBy([(t) => OrderingTerm(expression: t.id)]))
        .get();
  }

  Future<List<CachedTag>> getAllTags() {
    return (select(cachedTags)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .get();
  }

  Future<List<CachedTransaction>> getAllTransactions() {
    return (select(cachedTransactions)
          ..orderBy([
            (t) => OrderingTerm.desc(t.transactionDate),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
  }

  Future<void> clearAllCache() async {
    await transaction(() async {
      await delete(cachedWallets).go();
      await delete(cachedCategories).go();
      await delete(cachedTags).go();
      await delete(cachedTransactions).go();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'bauhaus_finance.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
