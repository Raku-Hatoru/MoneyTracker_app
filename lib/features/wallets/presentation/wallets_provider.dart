import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../auth/data/models/auth_models.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../auth/presentation/auth_controller.dart';

class WalletsRepository {
  const WalletsRepository({
    required this.dio,
    required this.database,
  });

  final Dio dio;
  final AppDatabase database;

  Future<List<WalletEntity>> fetchWallets() async {
    final response = await dio.get<Map<String, dynamic>>('/wallets');
    final list = (response.data?['data'] as List<dynamic>?) ?? const [];
    final wallets = list
        .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
        .toList();
    await database.replaceWallets(wallets.map((w) => w.toCompanion()).toList());
    return wallets;
  }

  Future<WalletEntity> updateInitialBalance({
    required int walletId,
    required int initialBalance,
  }) async {
    final response = await dio.put<Map<String, dynamic>>(
      '/wallets/$walletId',
      data: {'initial_balance': initialBalance},
    );
    final updated = WalletModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
    return updated;
  }

  Future<List<WalletEntity>> getCachedWallets() async {
    final rows = await database.getAllWallets();
    return rows
        .map(
          (r) => WalletEntity(
            id: r.id,
            userId: r.userId,
            name: r.name,
            type: r.type,
            initialBalance: r.initialBalance,
            currentBalance: r.currentBalance,
          ),
        )
        .toList();
  }
}

final walletsRepositoryProvider = Provider<WalletsRepository>((ref) {
  return WalletsRepository(
    dio: ref.watch(dioProvider),
    database: ref.watch(appDatabaseProvider),
  );
});

final walletsProvider =
    NotifierProvider<WalletsNotifier, List<WalletEntity>>(WalletsNotifier.new);

class WalletsNotifier extends Notifier<List<WalletEntity>> {
  @override
  List<WalletEntity> build() {
    final session = ref.watch(authControllerProvider).valueOrNull;
    return session?.wallets ?? const [];
  }

  Future<void> syncWallets(List<WalletEntity> wallets) async {
    state = wallets;
    final companions = wallets
        .map(
          (w) => WalletModel(
            id: w.id,
            userId: w.userId,
            name: w.name,
            type: w.type,
            initialBalance: w.initialBalance,
            currentBalance: w.currentBalance,
          ).toCompanion(),
        )
        .toList();
    await ref.read(appDatabaseProvider).replaceWallets(companions);
  }

  Future<void> refresh() async {
    final repo = ref.read(walletsRepositoryProvider);
    try {
      state = await repo.fetchWallets();
    } catch (_) {
      final cached = await repo.getCachedWallets();
      if (cached.isNotEmpty) {
        state = cached;
      }
    }
  }

  Future<void> updateInitialBalance(int walletId, int initialBalance) async {
    final repo = ref.read(walletsRepositoryProvider);
    await repo.updateInitialBalance(
      walletId: walletId,
      initialBalance: initialBalance,
    );
    await refresh();
  }
}
