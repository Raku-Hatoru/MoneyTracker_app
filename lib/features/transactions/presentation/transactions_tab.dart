import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/bauhaus_icons.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../domain/entities/transaction_entity.dart';
import 'quick_add_transaction_sheet.dart';
import 'transaction_filter_sheet.dart';
import 'transactions_provider.dart';

class TransactionsTab extends ConsumerStatefulWidget {
  const TransactionsTab({super.key});

  @override
  ConsumerState<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends ConsumerState<TransactionsTab> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(transactionFilterProvider).search;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final current = ref.read(transactionFilterProvider);
      ref.read(transactionFilterProvider.notifier).state =
          current.copyWith(search: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final filter = ref.watch(transactionFilterProvider);
    final feedAsync = ref.watch(transactionsControllerProvider);

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(transactionsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Net Ledger Strip (matching transaction_list_history mockup)
          feedAsync.when(
            data: (feed) => BauhausCard(
              showShadow: false,
              borderWidth: 2.5,
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NET LEDGER (NON-TRANSFER)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          IdrFormatter.format(
                            feed.summary.netCashflow,
                            showPlusSign: true,
                          ),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Masuk ${IdrFormatter.format(feed.summary.totalIncome)} • Keluar ${IdrFormatter.format(feed.summary.totalExpense)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      BauhausPrimitiveIcon(
                        shape: BauhausBadgeShape.circle,
                        color: c.primaryRed,
                        borderColor: c.border,
                      ),
                      const SizedBox(width: 4),
                      BauhausPrimitiveIcon(
                        shape: BauhausBadgeShape.square,
                        color: c.tertiaryBlue,
                        borderColor: c.border,
                      ),
                      const SizedBox(width: 4),
                      BauhausPrimitiveIcon(
                        shape: BauhausBadgeShape.triangle,
                        color: c.secondaryYellow,
                        borderColor: c.border,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),

          // Search Bar + Filter Button
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: c.surfaceCard,
                    border: Border.all(color: c.border, width: 2.5),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      Icon(Icons.search, color: c.ink, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.ink,
                          ),
                          decoration: InputDecoration(
                            hintText: 'CARI CATATAN, KATEGORI, TAG...',
                            hintStyle: theme.textTheme.labelSmall?.copyWith(
                              color: c.inkMuted,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: Icon(Icons.close, size: 18, color: c.ink),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => showTransactionFilterSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: filter.activeFilterCount > 0
                        ? c.secondaryYellow
                        : c.surfaceCard,
                    border: Border.all(color: c.border, width: 2.5),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.tune,
                        size: 18,
                        color: filter.activeFilterCount > 0
                            ? c.onSecondaryYellow
                            : c.ink,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        filter.activeFilterCount > 0
                            ? 'FILTER (${filter.activeFilterCount})'
                            : 'FILTER',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: filter.activeFilterCount > 0
                              ? c.onSecondaryYellow
                              : c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Quick Type Chips
          Row(
            children: [
              _QuickFilterChip(
                label: 'SEMUA',
                active: filter.type == null,
                onTap: () => ref.read(transactionFilterProvider.notifier).state =
                    filter.copyWith(clearType: true),
              ),
              const SizedBox(width: 6),
              _QuickFilterChip(
                label: 'KELUAR',
                active: filter.type == 'expense',
                onTap: () => ref.read(transactionFilterProvider.notifier).state =
                    filter.copyWith(type: 'expense'),
              ),
              const SizedBox(width: 6),
              _QuickFilterChip(
                label: 'MASUK',
                active: filter.type == 'income',
                onTap: () => ref.read(transactionFilterProvider.notifier).state =
                    filter.copyWith(type: 'income'),
              ),
              const SizedBox(width: 6),
              _QuickFilterChip(
                label: 'TRANSFER',
                active: filter.type == 'transfer',
                onTap: () => ref.read(transactionFilterProvider.notifier).state =
                    filter.copyWith(type: 'transfer'),
              ),
            ],
          ),

          // Removable Active Advanced Filter Chips
          _ActiveFilterChipsRow(filter: filter),
          const SizedBox(height: 14),

          // Transactions Grouped by Date
          feedAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => BauhausCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GAGAL MEMUAT TRANSAKSI', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Text(err.toString(), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            data: (feed) {
              if (feed.transactions.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BauhausPrimitiveIcon(
                            shape: BauhausBadgeShape.circle,
                            color: c.primaryRed,
                            borderColor: c.border,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          BauhausPrimitiveIcon(
                            shape: BauhausBadgeShape.square,
                            color: c.tertiaryBlue,
                            borderColor: c.border,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          BauhausPrimitiveIcon(
                            shape: BauhausBadgeShape.triangle,
                            color: c.secondaryYellow,
                            borderColor: c.border,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'BELUM ADA TRANSAKSI COCOK',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Coba hapus filter pencarian atau catat transaksi baru.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                      if (!filter.isEmpty) ...[
                        const SizedBox(height: 14),
                        BauhausButton(
                          label: 'RESET FILTER',
                          variant: BauhausButtonVariant.secondary,
                          expanded: false,
                          onPressed: () {
                            _searchController.clear();
                            ref.read(transactionFilterProvider.notifier).state =
                                const TransactionFilter();
                          },
                        ),
                      ],
                    ],
                  ),
                );
              }

              final grouped = _groupByDate(feed.transactions);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: grouped.entries.map((entry) {
                  final dateKey = entry.key;
                  final items = entry.value;
                  final dailyIn = items
                      .where((t) => t.isIncome)
                      .fold<int>(0, (s, t) => s + t.amount);
                  final dailyOut = items
                      .where((t) => t.isExpense)
                      .fold<int>(0, (s, t) => s + t.amount);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDateHeader(dateKey),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: c.ink,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Text(
                              '${dailyIn > 0 ? "+${IdrFormatter.format(dailyIn)} " : ""}${dailyOut > 0 ? "-${IdrFormatter.format(dailyOut)}" : ""}'
                                  .trim(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...items.map((tx) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _TransactionRowCard(
                                transaction: tx,
                                onTap: () => _showDetailSheet(context, tx),
                              ),
                            )),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Map<String, List<TransactionEntity>> _groupByDate(
    List<TransactionEntity> items,
  ) {
    final map = <String, List<TransactionEntity>>{};
    for (final item in items) {
      map.putIfAbsent(item.transactionDate, () => []).add(item);
    }
    return map;
  }

  String _formatDateHeader(String ymd) {
    final parsed = DateTime.tryParse(ymd);
    if (parsed == null) return ymd;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsed.year, parsed.month, parsed.day);
    if (target == today) return 'HARI INI';
    if (target == today.subtract(const Duration(days: 1))) return 'KEMARIN';
    return DateFormat('dd MMM yyyy').format(parsed).toUpperCase();
  }

  Future<void> _showDetailSheet(
    BuildContext context,
    TransactionEntity tx,
  ) async {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
            left: BorderSide(color: c.border, width: 3),
            right: BorderSide(color: c.border, width: 3),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BauhausBadge(
                    label: tx.isTransfer
                        ? 'TRANSFER'
                        : (tx.isIncome ? 'PEMASUKAN' : 'PENGELUARAN'),
                    backgroundColor: tx.isTransfer
                        ? c.secondaryYellow
                        : (tx.isIncome ? c.tertiaryBlue : c.primaryRed),
                    foregroundColor: tx.isTransfer
                        ? c.onSecondaryYellow
                        : Colors.white,
                  ),
                  Text(
                    tx.transactionDate,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                IdrFormatter.format(
                  tx.isExpense ? -tx.amount : tx.amount,
                  showPlusSign: tx.isIncome,
                ),
                style: theme.textTheme.displayLarge?.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Text(
                tx.isTransfer
                    ? '${tx.wallet?.name ?? "Bank"} → ${tx.destinationWallet?.name ?? "Tunai"}'
                    : '${tx.category?.name ?? "-"}${tx.subcategory != null ? " / ${tx.subcategory!.name}" : ""} • ${tx.wallet?.name ?? ""}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (tx.note != null && tx.note!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(tx.note!, style: theme.textTheme.bodyMedium),
              ],
              if (tx.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: tx.tags
                      .map((t) => BauhausBadge(label: '#${t.name}'))
                      .toList(),
                ),
              ],
              if (tx.receiptUrl != null) ...[
                const SizedBox(height: 14),
                Text(
                  'LAMPIRAN STRUK',
                  style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Image.network(
                    tx.receiptUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('Gagal memuat foto struk'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: BauhausButton(
                      label: 'EDIT',
                      leadingIcon: Icons.edit_outlined,
                      variant: BauhausButtonVariant.secondary,
                      onPressed: () {
                        Navigator.pop(ctx);
                        showQuickAddTransactionSheet(context, existing: tx);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BauhausButton(
                      label: 'HAPUS',
                      leadingIcon: Icons.delete_outline,
                      variant: BauhausButtonVariant.primary,
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await ref
                            .read(transactionsControllerProvider.notifier)
                            .deleteTransaction(tx.id);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? c.secondaryYellow : c.surfaceCard,
            border: Border.all(color: c.border, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: active ? c.onSecondaryYellow : c.ink,
                ),
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterChipsRow extends ConsumerWidget {
  const _ActiveFilterChipsRow({required this.filter});

  final TransactionFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final wallets = ref.watch(walletsProvider);
    final categories =
        ref.watch(categoriesControllerProvider).valueOrNull ?? const [];

    final chips = <({String label, VoidCallback onRemove})>[];

    if (filter.dateFrom != null || filter.dateTo != null) {
      chips.add((
        label: 'TGL: ${filter.dateFrom ?? "..."} - ${filter.dateTo ?? "..."}',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearDateFrom: true, clearDateTo: true),
      ));
    }
    if (filter.walletId != null) {
      final wName = wallets
              .where((w) => w.id == filter.walletId)
              .firstOrNull
              ?.name ??
          'Dompet';
      chips.add((
        label: 'DOMPET: $wName',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearWalletId: true),
      ));
    }
    if (filter.categoryId != null) {
      final cName = categories
              .where((cat) => cat.id == filter.categoryId)
              .firstOrNull
              ?.name ??
          'Kategori';
      chips.add((
        label: 'KAT: $cName',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearCategoryId: true, clearSubcategoryId: true),
      ));
    }
    if (filter.subcategoryId != null) {
      final sName = categories
              .where((cat) => cat.id == filter.subcategoryId)
              .firstOrNull
              ?.name ??
          'Subkategori';
      chips.add((
        label: 'SUB: $sName',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearSubcategoryId: true),
      ));
    }
    if (filter.minAmount != null || filter.maxAmount != null) {
      chips.add((
        label:
            'RP: ${filter.minAmount != null ? IdrFormatter.formatNumberOnly(filter.minAmount!) : "0"} - ${filter.maxAmount != null ? IdrFormatter.formatNumberOnly(filter.maxAmount!) : "∞"}',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearMinAmount: true, clearMaxAmount: true),
      ));
    }
    if (filter.tag != null && filter.tag!.isNotEmpty) {
      chips.add((
        label: '#${filter.tag}',
        onRemove: () => ref.read(transactionFilterProvider.notifier).state =
            filter.copyWith(clearTag: true),
      ));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: chips.map((chip) {
          return GestureDetector(
            onTap: chip.onRemove,
            child: BauhausBadge(
              label: '${chip.label} ✕',
              backgroundColor: c.tertiaryBlue,
              foregroundColor: c.onTertiaryBlue,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TransactionRowCard extends StatelessWidget {
  const _TransactionRowCard({
    required this.transaction,
    required this.onTap,
  });

  final TransactionEntity transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    final badgeColor = transaction.isTransfer
        ? c.tertiaryBlue
        : BauhausIcons.parseHex(
            transaction.category?.colorHex ?? '#1C1B1B',
            fallback: c.primaryRed,
          );

    final title = transaction.note != null && transaction.note!.isNotEmpty
        ? transaction.note!
        : (transaction.isTransfer
            ? '${transaction.wallet?.name ?? "Bank"} → ${transaction.destinationWallet?.name ?? "Tunai"}'
            : (transaction.category?.name ?? 'Transaksi'));

    final subtitle = transaction.isTransfer
        ? 'TRANSFER • ${transaction.wallet?.name ?? ""} → ${transaction.destinationWallet?.name ?? ""}'
        : '${transaction.category?.name ?? "-"}${transaction.subcategory != null ? " / ${transaction.subcategory!.name}" : ""} • ${transaction.wallet?.name ?? ""}';

    final amountText = transaction.isTransfer
        ? IdrFormatter.format(transaction.amount)
        : IdrFormatter.format(
            transaction.isExpense ? -transaction.amount : transaction.amount,
            showPlusSign: transaction.isIncome,
          );

    final amountColor = transaction.isIncome
        ? c.tertiaryBlue
        : (transaction.isTransfer ? c.inkMuted : c.ink);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          border: Border.all(color: c.border, width: 2.5),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: badgeColor,
                border: Border.all(color: c.border, width: 2),
              ),
              alignment: Alignment.center,
              child: Icon(
                transaction.isTransfer
                    ? Icons.swap_horiz
                    : BauhausIcons.resolve(
                        transaction.category?.icon ?? 'category',
                      ),
                color: badgeColor.computeLuminance() > 0.45
                    ? Colors.black
                    : Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                      ),
                      if (transaction.receiptUrl != null) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.attach_file, size: 14, color: c.tertiaryBlue),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              amountText,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: amountColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
