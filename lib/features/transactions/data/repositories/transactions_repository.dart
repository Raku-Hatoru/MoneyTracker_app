import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../domain/entities/transaction_entity.dart';
import '../models/transaction_models.dart';

class TransactionsRepository {
  const TransactionsRepository({
    required this.dio,
    required this.database,
  });

  final Dio dio;
  final AppDatabase database;

  Future<TransactionFeedResult> fetchTransactions(
    TransactionFilter filter, {
    int perPage = 50,
  }) async {
    final queryParams = {
      ...filter.toQueryParameters(),
      'per_page': perPage,
    };

    final response = await dio.get<Map<String, dynamic>>(
      '/transactions',
      queryParameters: queryParams,
    );

    final body = response.data ?? const {};
    final dataList = (body['data'] as List<dynamic>?) ?? const [];
    final transactions = dataList
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final summaryJson =
        (body['meta']?['summary'] as Map<String, dynamic>?) ?? const {};
    final summary = TransactionSummaryEntity(
      totalIncome: (summaryJson['total_income'] as num?)?.toInt() ?? 0,
      totalExpense: (summaryJson['total_expense'] as num?)?.toInt() ?? 0,
      netCashflow: (summaryJson['net_cashflow'] as num?)?.toInt() ?? 0,
    );

    final walletsJson = (body['wallets'] as List<dynamic>?) ?? const [];
    final wallets = walletsJson
        .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
        .toList();

    if (wallets.isNotEmpty) {
      await database.replaceWallets(wallets.map((w) => w.toCompanion()).toList());
    }
    if (filter.isEmpty) {
      await database.replaceTransactions(
        transactions.map((t) => t.toCompanion()).toList(),
      );
    }

    return TransactionFeedResult(
      transactions: transactions,
      summary: summary,
      wallets: wallets,
      fromCache: false,
    );
  }

  Future<TransactionFeedResult?> getCachedFeed() async {
    final rows = await database.getAllTransactions();
    if (rows.isEmpty) return null;

    final walletsRows = await database.getAllWallets();
    final categoryRows = await database.getAllCategories();

    final walletById = {
      for (final w in walletsRows)
        w.id: WalletEntity(
          id: w.id,
          userId: w.userId,
          name: w.name,
          type: w.type,
          initialBalance: w.initialBalance,
          currentBalance: w.currentBalance,
        ),
    };
    final catById = {
      for (final c in categoryRows)
        c.id: CategoryEntity(
          id: c.id,
          userId: c.userId,
          parentId: c.parentId,
          name: c.name,
          type: c.type,
          icon: c.icon,
          colorHex: c.colorHex,
        ),
    };

    var totalIncome = 0;
    var totalExpense = 0;
    final transactions = rows.map((r) {
      if (r.type == 'income') totalIncome += r.amount;
      if (r.type == 'expense') totalExpense += r.amount;

      final decodedTags = (jsonDecode(r.tagsJson) as List<dynamic>)
          .map((e) => TagModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return TransactionEntity(
        id: r.id,
        userId: r.userId,
        walletId: r.walletId,
        destinationWalletId: r.destinationWalletId,
        categoryId: r.categoryId,
        subcategoryId: r.subcategoryId,
        type: r.type,
        amount: r.amount,
        transactionDate: r.transactionDate,
        note: r.note,
        receiptPath: r.receiptPath,
        receiptUrl: r.receiptUrl,
        wallet: walletById[r.walletId],
        destinationWallet: r.destinationWalletId != null
            ? walletById[r.destinationWalletId!]
            : null,
        category: r.categoryId != null ? catById[r.categoryId!] : null,
        subcategory: r.subcategoryId != null ? catById[r.subcategoryId!] : null,
        tags: decodedTags,
      );
    }).toList();

    return TransactionFeedResult(
      transactions: transactions,
      summary: TransactionSummaryEntity(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        netCashflow: totalIncome - totalExpense,
      ),
      wallets: walletById.values.toList(),
      fromCache: true,
    );
  }

  Future<List<WalletEntity>> saveTransaction({
    int? existingId,
    required String type,
    required int amount,
    required int walletId,
    int? destinationWalletId,
    int? categoryId,
    int? subcategoryId,
    required String transactionDate,
    String? note,
    List<String> tags = const [],
    File? receiptFile,
    bool removeReceipt = false,
  }) async {
    final fields = <String, dynamic>{
      'type': type,
      'amount': amount,
      'wallet_id': walletId,
      if (destinationWalletId != null)
        'destination_wallet_id': destinationWalletId,
      if (categoryId != null) 'category_id': categoryId,
      if (subcategoryId != null) 'subcategory_id': subcategoryId,
      'transaction_date': transactionDate,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      'tags': jsonEncode(tags),
      if (removeReceipt) 'remove_receipt': 1,
    };

    Response<Map<String, dynamic>> response;

    if (receiptFile != null) {
      final formData = FormData.fromMap({
        ...fields,
        if (existingId != null) '_method': 'PUT',
        'receipt_image': await MultipartFile.fromFile(
          receiptFile.path,
          filename: receiptFile.path.split('/').last,
        ),
      });
      response = await dio.post<Map<String, dynamic>>(
        existingId != null ? '/transactions/$existingId' : '/transactions',
        data: formData,
      );
    } else if (existingId != null) {
      response = await dio.put<Map<String, dynamic>>(
        '/transactions/$existingId',
        data: {
          ...fields,
          'tags': tags,
        },
      );
    } else {
      response = await dio.post<Map<String, dynamic>>(
        '/transactions',
        data: {
          ...fields,
          'tags': tags,
        },
      );
    }

    final walletsJson =
        (response.data?['wallets'] as List<dynamic>?) ?? const [];
    return walletsJson
        .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<WalletEntity>> deleteTransaction(int id) async {
    final response =
        await dio.delete<Map<String, dynamic>>('/transactions/$id');
    final walletsJson =
        (response.data?['wallets'] as List<dynamic>?) ?? const [];
    return walletsJson
        .map((e) => WalletModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TagEntity>> fetchTags({String? query}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/tags',
        queryParameters: query != null && query.isNotEmpty ? {'q': query} : null,
      );
      final list = (response.data?['data'] as List<dynamic>?) ?? const [];
      final tags = list
          .map((e) => TagModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (query == null || query.isEmpty) {
        await database.replaceTags(tags.map((t) => t.toCompanion()).toList());
      }
      return tags;
    } catch (_) {
      final cached = await database.getAllTags();
      return cached
          .map((r) => TagEntity(id: r.id, userId: r.userId, name: r.name))
          .toList();
    }
  }
}

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  return TransactionsRepository(
    dio: ref.watch(dioProvider),
    database: ref.watch(appDatabaseProvider),
  );
});
