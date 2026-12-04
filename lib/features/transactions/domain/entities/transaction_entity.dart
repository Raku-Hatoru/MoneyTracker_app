import '../../../auth/domain/entities/auth_entities.dart';

class TagEntity {
  const TagEntity({
    required this.id,
    required this.userId,
    required this.name,
  });

  final int id;
  final int userId;
  final String name;
}

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.userId,
    required this.walletId,
    this.destinationWalletId,
    this.categoryId,
    this.subcategoryId,
    required this.type,
    required this.amount,
    required this.transactionDate,
    this.note,
    this.receiptPath,
    this.receiptUrl,
    this.wallet,
    this.destinationWallet,
    this.category,
    this.subcategory,
    this.tags = const [],
  });

  final int id;
  final int userId;
  final int walletId;
  final int? destinationWalletId;
  final int? categoryId;
  final int? subcategoryId;
  final String type; // 'income' | 'expense' | 'transfer'
  final int amount;
  final String transactionDate; // 'YYYY-MM-DD'
  final String? note;
  final String? receiptPath;
  final String? receiptUrl;
  final WalletEntity? wallet;
  final WalletEntity? destinationWallet;
  final CategoryEntity? category;
  final CategoryEntity? subcategory;
  final List<TagEntity> tags;

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
  bool get isTransfer => type == 'transfer';
}

class TransactionSummaryEntity {
  const TransactionSummaryEntity({
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
  });

  final int totalIncome;
  final int totalExpense;
  final int netCashflow;

  static const empty = TransactionSummaryEntity(
    totalIncome: 0,
    totalExpense: 0,
    netCashflow: 0,
  );
}

class TransactionFeedResult {
  const TransactionFeedResult({
    required this.transactions,
    required this.summary,
    required this.wallets,
    required this.fromCache,
  });

  final List<TransactionEntity> transactions;
  final TransactionSummaryEntity summary;
  final List<WalletEntity> wallets;
  final bool fromCache;
}

class TransactionFilter {
  const TransactionFilter({
    this.search = '',
    this.dateFrom,
    this.dateTo,
    this.type,
    this.categoryId,
    this.subcategoryId,
    this.walletId,
    this.minAmount,
    this.maxAmount,
    this.tag,
  });

  final String search;
  final String? dateFrom;
  final String? dateTo;
  final String? type; // 'income' | 'expense' | 'transfer'
  final int? categoryId;
  final int? subcategoryId;
  final int? walletId;
  final int? minAmount;
  final int? maxAmount;
  final String? tag;

  bool get isEmpty =>
      search.trim().isEmpty &&
      dateFrom == null &&
      dateTo == null &&
      type == null &&
      categoryId == null &&
      subcategoryId == null &&
      walletId == null &&
      minAmount == null &&
      maxAmount == null &&
      (tag == null || tag!.trim().isEmpty);

  int get activeFilterCount {
    var count = 0;
    if (dateFrom != null || dateTo != null) count++;
    if (type != null) count++;
    if (categoryId != null) count++;
    if (subcategoryId != null) count++;
    if (walletId != null) count++;
    if (minAmount != null || maxAmount != null) count++;
    if (tag != null && tag!.trim().isNotEmpty) count++;
    return count;
  }

  Map<String, dynamic> toQueryParameters() {
    final map = <String, dynamic>{};
    if (search.trim().isNotEmpty) map['search'] = search.trim();
    if (dateFrom != null) map['date_from'] = dateFrom;
    if (dateTo != null) map['date_to'] = dateTo;
    if (type != null) map['type'] = type;
    if (categoryId != null) map['category_id'] = categoryId;
    if (subcategoryId != null) map['subcategory_id'] = subcategoryId;
    if (walletId != null) map['wallet_id'] = walletId;
    if (minAmount != null) map['min_amount'] = minAmount;
    if (maxAmount != null) map['max_amount'] = maxAmount;
    if (tag != null && tag!.trim().isNotEmpty) map['tag'] = tag!.trim();
    return map;
  }

  TransactionFilter copyWith({
    String? search,
    String? dateFrom,
    bool clearDateFrom = false,
    String? dateTo,
    bool clearDateTo = false,
    String? type,
    bool clearType = false,
    int? categoryId,
    bool clearCategoryId = false,
    int? subcategoryId,
    bool clearSubcategoryId = false,
    int? walletId,
    bool clearWalletId = false,
    int? minAmount,
    bool clearMinAmount = false,
    int? maxAmount,
    bool clearMaxAmount = false,
    String? tag,
    bool clearTag = false,
  }) {
    return TransactionFilter(
      search: search ?? this.search,
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      subcategoryId:
          clearSubcategoryId ? null : (subcategoryId ?? this.subcategoryId),
      walletId: clearWalletId ? null : (walletId ?? this.walletId),
      minAmount: clearMinAmount ? null : (minAmount ?? this.minAmount),
      maxAmount: clearMaxAmount ? null : (maxAmount ?? this.maxAmount),
      tag: clearTag ? null : (tag ?? this.tag),
    );
  }
}
