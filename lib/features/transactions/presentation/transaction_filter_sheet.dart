import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../domain/entities/transaction_entity.dart';
import 'transactions_provider.dart';

Future<void> showTransactionFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const TransactionFilterSheet(),
  );
}

class TransactionFilterSheet extends ConsumerStatefulWidget {
  const TransactionFilterSheet({super.key});

  @override
  ConsumerState<TransactionFilterSheet> createState() =>
      _TransactionFilterSheetState();
}

class _TransactionFilterSheetState
    extends ConsumerState<TransactionFilterSheet> {
  late TransactionFilter _draft;
  late TextEditingController _minController;
  late TextEditingController _maxController;
  late TextEditingController _tagController;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(transactionFilterProvider);
    _minController = TextEditingController(
      text: _draft.minAmount != null
          ? IdrFormatter.formatNumberOnly(_draft.minAmount!)
          : '',
    );
    _maxController = TextEditingController(
      text: _draft.maxAmount != null
          ? IdrFormatter.formatNumberOnly(_draft.maxAmount!)
          : '',
    );
    _tagController = TextEditingController(text: _draft.tag ?? '');
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final current = isFrom ? _draft.dateFrom : _draft.dateTo;
    final initial = current != null
        ? (DateTime.tryParse(current) ?? DateTime.now())
        : DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        _draft = isFrom
            ? _draft.copyWith(dateFrom: formatted)
            : _draft.copyWith(dateTo: formatted);
      });
    }
  }

  void _apply() {
    final minVal = _minController.text.trim().isEmpty
        ? null
        : IdrFormatter.parseDigits(_minController.text);
    final maxVal = _maxController.text.trim().isEmpty
        ? null
        : IdrFormatter.parseDigits(_maxController.text);
    final tagVal = _tagController.text.trim();

    final finalFilter = _draft.copyWith(
      minAmount: minVal,
      clearMinAmount: minVal == null,
      maxAmount: maxVal,
      clearMaxAmount: maxVal == null,
      tag: tagVal.isEmpty ? null : tagVal,
      clearTag: tagVal.isEmpty,
    );

    ref.read(transactionFilterProvider.notifier).state = finalFilter;
    Navigator.pop(context);
  }

  void _resetAll() {
    ref.read(transactionFilterProvider.notifier).state =
        TransactionFilter(search: _draft.search);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final wallets = ref.watch(walletsProvider);
    final categories =
        ref.watch(categoriesControllerProvider).valueOrNull ?? const [];
    final tags = ref.watch(tagsProvider).valueOrNull ?? const [];

    final rootCategories = categories.where((cat) {
      if (cat.parentId != null) return false;
      if (_draft.type == 'income' || _draft.type == 'expense') {
        return cat.type == _draft.type;
      }
      return true;
    }).toList();

    final subcategories = _draft.categoryId == null
        ? <CategoryEntity>[]
        : categories.where((cat) => cat.parentId == _draft.categoryId).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
            left: BorderSide(color: c.border, width: 3),
            right: BorderSide(color: c.border, width: 3),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FILTER LANJUTAN',
                    style: theme.textTheme.headlineSmall?.copyWith(color: c.ink),
                  ),
                  TextButton(
                    onPressed: _resetAll,
                    child: Text(
                      'RESET SEMUA',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: c.primaryRed,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Rentang Tanggal
              Text(
                'RENTANG TANGGAL',
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _DatePickBox(
                      label: 'DARI',
                      value: _draft.dateFrom ?? 'Pilih tanggal',
                      onTap: () => _pickDate(isFrom: true),
                      onClear: _draft.dateFrom != null
                          ? () => setState(
                                () => _draft =
                                    _draft.copyWith(clearDateFrom: true),
                              )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DatePickBox(
                      label: 'SAMPAI',
                      value: _draft.dateTo ?? 'Pilih tanggal',
                      onTap: () => _pickDate(isFrom: false),
                      onClear: _draft.dateTo != null
                          ? () => setState(
                                () =>
                                    _draft = _draft.copyWith(clearDateTo: true),
                              )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Tipe Transaksi
              Text(
                'TIPE TRANSAKSI',
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterOptionChip(
                    label: 'SEMUA',
                    selected: _draft.type == null,
                    onTap: () => setState(() {
                      _draft = _draft.copyWith(
                        clearType: true,
                        clearCategoryId: true,
                        clearSubcategoryId: true,
                      );
                    }),
                  ),
                  _FilterOptionChip(
                    label: 'KELUAR',
                    selected: _draft.type == 'expense',
                    onTap: () => setState(() {
                      _draft = _draft.copyWith(
                        type: 'expense',
                        clearCategoryId: true,
                        clearSubcategoryId: true,
                      );
                    }),
                  ),
                  _FilterOptionChip(
                    label: 'MASUK',
                    selected: _draft.type == 'income',
                    onTap: () => setState(() {
                      _draft = _draft.copyWith(
                        type: 'income',
                        clearCategoryId: true,
                        clearSubcategoryId: true,
                      );
                    }),
                  ),
                  _FilterOptionChip(
                    label: 'TRANSFER',
                    selected: _draft.type == 'transfer',
                    onTap: () => setState(() {
                      _draft = _draft.copyWith(
                        type: 'transfer',
                        clearCategoryId: true,
                        clearSubcategoryId: true,
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Dompet
              Text(
                'DOMPET',
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterOptionChip(
                    label: 'SEMUA DOMPET',
                    selected: _draft.walletId == null,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(clearWalletId: true),
                    ),
                  ),
                  ...wallets.map((w) {
                    return _FilterOptionChip(
                      label: w.name.toUpperCase(),
                      selected: _draft.walletId == w.id,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(walletId: w.id),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),

              // Kategori & Subkategori
              if (_draft.type != 'transfer') ...[
                Text(
                  'KATEGORI',
                  style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterOptionChip(
                      label: 'SEMUA KATEGORI',
                      selected: _draft.categoryId == null,
                      onTap: () => setState(() {
                        _draft = _draft.copyWith(
                          clearCategoryId: true,
                          clearSubcategoryId: true,
                        );
                      }),
                    ),
                    ...rootCategories.map((cat) {
                      return _FilterOptionChip(
                        label: cat.name.toUpperCase(),
                        selected: _draft.categoryId == cat.id,
                        onTap: () => setState(() {
                          _draft = _draft.copyWith(
                            categoryId: cat.id,
                            clearSubcategoryId: true,
                          );
                        }),
                      );
                    }),
                  ],
                ),
                if (subcategories.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'SUBKATEGORI',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterOptionChip(
                        label: 'SEMUA',
                        selected: _draft.subcategoryId == null,
                        onTap: () => setState(
                          () => _draft =
                              _draft.copyWith(clearSubcategoryId: true),
                        ),
                      ),
                      ...subcategories.map((sub) {
                        return _FilterOptionChip(
                          label: sub.name.toUpperCase(),
                          selected: _draft.subcategoryId == sub.id,
                          onTap: () => setState(
                            () =>
                                _draft = _draft.copyWith(subcategoryId: sub.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
              ],

              // Rentang Nominal Min - Max
              Text(
                'RENTANG NOMINAL (RP)',
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _NominalField(
                      label: 'MINIMUM',
                      controller: _minController,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NominalField(
                      label: 'MAKSIMUM',
                      controller: _maxController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Tag
              BauhausInput(
                label: 'FILTER TAG',
                controller: _tagController,
                hintText: 'Contoh: kopi',
              ),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: tags.take(10).map((t) {
                    return GestureDetector(
                      onTap: () => setState(() => _tagController.text = t.name),
                      child: BauhausBadge(
                        label: '#${t.name}',
                        backgroundColor: _tagController.text == t.name
                            ? c.secondaryYellow
                            : c.surfaceContainer,
                        foregroundColor: c.ink,
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 20),

              BauhausButton(
                label: 'TERAPKAN FILTER',
                trailingIcon: Icons.check,
                onPressed: _apply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePickBox extends StatelessWidget {
  const _DatePickBox({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          border: Border.all(color: c.border, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.inkMuted,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close, size: 16, color: c.primaryRed),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.secondaryYellow : c.surfaceCard,
          border: Border.all(color: c.border, width: 2),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? c.onSecondaryYellow : c.ink,
              ),
        ),
      ),
    );
  }
}

class _NominalField extends StatelessWidget {
  const _NominalField({
    required this.label,
    required this.controller,
  });

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        border: Border.all(color: c.border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
          ),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              IdrCurrencyInputFormatter(),
            ],
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.ink,
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              prefixText: 'Rp ',
              hintText: '-',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 4),
            ),
          ),
        ],
      ),
    );
  }
}
