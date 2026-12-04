import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../../categories/presentation/categories_provider.dart';
import '../../data/planning_models.dart';
import '../planning_providers.dart';

class BudgetsSection extends ConsumerWidget {
  const BudgetsSection({super.key});

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final period = ref.watch(budgetPeriodProvider);
    final budgetsAsync = ref.watch(budgetsControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(budgetsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Month/Year Switcher + Add Budget Button
          Row(
            children: [
              Expanded(
                child: BauhausCard(
                  showShadow: false,
                  borderWidth: 2.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.chevron_left, color: c.ink),
                        onPressed: () => _shiftPeriod(ref, -1),
                      ),
                      Text(
                        '${_months[period.month - 1]} ${period.year}',
                        style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                      ),
                      IconButton(
                        icon: Icon(Icons.chevron_right, color: c.ink),
                        onPressed: () => _shiftPeriod(ref, 1),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              BauhausButton(
                label: '+ BUDGET',
                expanded: false,
                variant: BauhausButtonVariant.secondary,
                onPressed: () => _openBudgetForm(context),
              ),
            ],
          ),
          const SizedBox(height: 14),

          budgetsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => BauhausCard(child: Text('Gagal memuat: $err')),
            data: (items) {
              if (items.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Belum ada anggaran di periode ini. Ketuk + BUDGET untuk menetapkan batas pengeluaran per kategori.',
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }

              final totalLimit =
                  items.fold<int>(0, (s, b) => s + b.limitAmount);
              final totalSpent =
                  items.fold<int>(0, (s, b) => s + b.spentAmount);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BauhausCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'TOTAL ANGGARAN BULANAN',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                            BauhausBadge(
                              label:
                                  '${_months[period.month - 1]} ${period.year}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${IdrFormatter.format(totalSpent)} / ${IdrFormatter.format(totalLimit)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: c.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...items.map((budget) {
                    final (barColor, statusLabel, fgColor) =
                        _statusStyle(budget.alertLevel, c);
                    final ratio = (budget.percentage / 100).clamp(0.0, 1.0);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BauhausCard(
                        showShadow: false,
                        borderWidth: 2.5,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    (budget.category?.name ?? 'KATEGORI')
                                        .toUpperCase(),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                                BauhausBadge(
                                  label:
                                      '$statusLabel (${budget.percentage.toStringAsFixed(0)}%)',
                                  backgroundColor: barColor,
                                  foregroundColor: fgColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 16,
                              decoration: BoxDecoration(
                                color: c.surfaceContainer,
                                border: Border.all(color: c.border, width: 2),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: ratio,
                                child: Container(color: barColor),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${IdrFormatter.format(budget.spentAmount)} / ${IdrFormatter.format(budget.limitAmount)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: c.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => _openBudgetForm(
                                        context,
                                        existing: budget,
                                      ),
                                      child: Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: c.ink,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    InkWell(
                                      onTap: () => ref
                                          .read(budgetsControllerProvider
                                              .notifier)
                                          .deleteBudget(budget.id),
                                      child: Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: c.primaryRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _shiftPeriod(WidgetRef ref, int deltaMonths) {
    final p = ref.read(budgetPeriodProvider);
    final dt = DateTime(p.year, p.month + deltaMonths);
    ref.read(budgetPeriodProvider.notifier).state =
        (month: dt.month, year: dt.year);
  }

  (Color, String, Color) _statusStyle(String level, BauhausColors c) {
    return switch (level) {
      'exceeded_100' => (c.primaryRed, 'MELEWATI BATAS', Colors.white),
      'critical_90' => (const Color(0xFFD95D39), 'KRITIS 90%', Colors.white),
      'warning_75' => (c.secondaryYellow, 'WASPADA 75%', c.onSecondaryYellow),
      _ => (c.tertiaryBlue, 'AMAN', Colors.white),
    };
  }

  Future<void> _openBudgetForm(
    BuildContext context, {
    BudgetEntity? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BudgetFormSheet(existing: existing),
    );
  }
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  const _BudgetFormSheet({this.existing});

  final BudgetEntity? existing;

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  late final TextEditingController _limitController;
  int? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _limitController = TextEditingController(
      text: widget.existing != null
          ? IdrFormatter.formatNumberOnly(widget.existing!.limitAmount)
          : '',
    );
    _categoryId = widget.existing?.categoryId;
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final categories =
        ref.watch(categoriesControllerProvider).valueOrNull ?? const [];
    final expenseRoots = categories
        .where((cat) => cat.type == 'expense' && cat.parentId == null)
        .toList();

    _categoryId ??= expenseRoots.firstOrNull?.id;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
            left: BorderSide(color: c.border, width: 3),
            right: BorderSide(color: c.border, width: 3),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing != null ? 'EDIT ANGGARAN' : 'ANGGARAN BARU',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            if (widget.existing == null && expenseRoots.isNotEmpty) ...[
              Text(
                'KATEGORI PENGELUARAN',
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: expenseRoots.map((cat) {
                  final selected = _categoryId == cat.id;
                  return GestureDetector(
                    onTap: () => setState(() => _categoryId = cat.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? c.secondaryYellow : c.surfaceCard,
                        border: Border.all(color: c.border, width: 2),
                      ),
                      child: Text(
                        cat.name.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: selected ? c.onSecondaryYellow : c.ink,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.surfaceCard,
                border: Border.all(color: c.border, width: 2.5),
              ),
              child: TextField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  IdrCurrencyInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'BATAS ANGGARAN (RP)',
                  prefixText: 'Rp ',
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            BauhausButton(
              label: 'SIMPAN ANGGARAN',
              isLoading: _saving,
              onPressed: _saving
                  ? null
                  : () async {
                      final limit =
                          IdrFormatter.parseDigits(_limitController.text);
                      if (limit <= 0 || _categoryId == null) return;
                      setState(() => _saving = true);
                      await ref
                          .read(budgetsControllerProvider.notifier)
                          .saveBudget(
                            existingId: widget.existing?.id,
                            categoryId: _categoryId!,
                            limitAmount: limit,
                          );
                      if (context.mounted) Navigator.pop(context);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
