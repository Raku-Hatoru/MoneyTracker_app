import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../domain/entities/transaction_entity.dart';

class TagModel extends TagEntity {
  const TagModel({
    required super.id,
    required super.userId,
    required super.name,
  });

  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String,
    );
  }

  CachedTagsCompanion toCompanion() {
    return CachedTagsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
    );
  }
}

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.userId,
    required super.walletId,
    super.destinationWalletId,
    super.categoryId,
    super.subcategoryId,
    required super.type,
    required super.amount,
    required super.transactionDate,
    super.note,
    super.receiptPath,
    super.receiptUrl,
    super.wallet,
    super.destinationWallet,
    super.category,
    super.subcategory,
    super.tags,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawReceiptUrl = json['receipt_url'] as String?;
    final resolvedReceiptUrl = _resolveReceiptUrl(rawReceiptUrl);

    final tagsList = (json['tags'] as List<dynamic>?) ?? const [];

    return TransactionModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      walletId: (json['wallet_id'] as num).toInt(),
      destinationWalletId: (json['destination_wallet_id'] as num?)?.toInt(),
      categoryId: (json['category_id'] as num?)?.toInt(),
      subcategoryId: (json['subcategory_id'] as num?)?.toInt(),
      type: json['type'] as String,
      amount: (json['amount'] as num).toInt(),
      transactionDate: _normalizeDate(json['transaction_date'] as String),
      note: json['note'] as String?,
      receiptPath: json['receipt_path'] as String?,
      receiptUrl: resolvedReceiptUrl,
      wallet: json['wallet'] is Map<String, dynamic>
          ? WalletModel.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
      destinationWallet: json['destination_wallet'] is Map<String, dynamic>
          ? WalletModel.fromJson(
              json['destination_wallet'] as Map<String, dynamic>,
            )
          : null,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      subcategory: json['subcategory'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['subcategory'] as Map<String, dynamic>)
          : null,
      tags: tagsList
          .map((e) => TagModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  CachedTransactionsCompanion toCompanion() {
    final encodedTags = jsonEncode(
      tags
          .map((t) => {'id': t.id, 'user_id': t.userId, 'name': t.name})
          .toList(),
    );

    return CachedTransactionsCompanion(
      id: Value(id),
      userId: Value(userId),
      walletId: Value(walletId),
      destinationWalletId: Value(destinationWalletId),
      categoryId: Value(categoryId),
      subcategoryId: Value(subcategoryId),
      type: Value(type),
      amount: Value(amount),
      transactionDate: Value(transactionDate),
      note: Value(note),
      receiptPath: Value(receiptPath),
      receiptUrl: Value(receiptUrl),
      tagsJson: Value(encodedTags),
    );
  }

  static String _normalizeDate(String raw) {
    if (raw.length >= 10) return raw.substring(0, 10);
    return raw;
  }

  static String? _resolveReceiptUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('http://localhost') || raw.startsWith('http://127.0.0.1')) {
      final parsed = Uri.tryParse(raw);
      if (parsed != null) {
        return '${resolveStorageBaseOrigin()}${parsed.path}';
      }
    }
    if (raw.startsWith('/')) {
      return '${resolveStorageBaseOrigin()}$raw';
    }
    return raw;
  }
}
