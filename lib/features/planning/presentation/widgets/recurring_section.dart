import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../../categories/presentation/categories_provider.dart';
import '../../../wallets/presentation/wallets_provider.dart';
import '../../data/planning_models.dart';
import '../planning_providers.dart';

class RecurringSection extends ConsumerWidget {
  const RecurringSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final itemsAsync = ref.watch(recurringControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(recurringControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'JADWAL OTOMATIS (#3)',
                style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
              ),
              BauhausButton(
                label: '+ JADWAL',
                expanded: false,
                variant: BauhausButtonVariant.secondary,
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => BauhausCard(child: Text('Error: $err')),
            data: (items) {
              if (items.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Belum ada transaksi berulang. Tambahkan gaji bulanan, sewa, atau langganan otomatis.',
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }
              return Column(
                children: items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BauhausCard(
                      showShadow: false,
                      borderWidth: 2.5,
                      leftStripeColor:
                          item.type == 'income' ? c.tertiaryBlue : c.primaryRed,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.title.toUpperCase(),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: c.ink,
                                  ),
                                ),
                              ),
                              Switch(
                                value: item.isActive,
                                activeThumbColor: c.secondaryYellow,
                                onChanged: (_) => ref
                                    .read(recurringControllerProvider.notifier)
                                    .toggle(item.id),
                              ),
                            ],
                          ),
                          Text(
                            IdrFormatter.format(item.amount),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: item.type == 'income'
                                  ? c.tertiaryBlue
                                  : c.primaryRed,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              BauhausBadge(
                                label:
                                    '${item.frequency.toUpperCase()} • NEXT: ${item.nextRunDate}',
                                backgroundColor: c.surfaceContainer,
                                foregroundColor: c.ink,
                              ),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        _openForm(context, existing: item),
                                    child: Icon(Icons.edit_outlined,
                                        size: 18, color: c.ink),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: () => ref
                                        .read(recurringControllerProvider
                                            .notifier)
                                        .delete(item.id),
                                    child: Icon(Icons.delete_outline,
                                        size: 18, color: c.primaryRed),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Future<void> _openForm(
    BuildContext context, {
    RecurringTransactionEntity? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RecurringFormSheet(existing: existing),
    );
  }
}

class _RecurringFormSheet extends ConsumerStatefulWidget {
  const _RecurringFormSheet({this.existing});

  final RecurringTransactionEntity? existing;

  @override
  ConsumerState<_RecurringFormSheet> createState() =>
      _RecurringFormSheetState();
}

class _RecurringFormSheetState extends ConsumerState<_RecurringFormSheet> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late String _type;
  late String _frequency;
  late DateTime _startDate;
  int? _walletId;
  int? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleController = TextEditingController(text: ex?.title ?? '');
    _amountController = TextEditingController(
      text: ex != null ? IdrFormatter.formatNumberOnly(ex.amount) : '',
    );
    _type = ex?.type ?? 'expense';
    _frequency = ex?.frequency ?? 'monthly';
    _startDate = ex != null
        ? (DateTime.tryParse(ex.startDate) ?? DateTime.now())
        : DateTime.now();
    _walletId = ex?.walletId;
    _categoryId = ex?.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final wallets = ref.watch(walletsProvider);
    final categories =
        ref.watch(categoriesControllerProvider).valueOrNull ?? const [];
    final matchingCats = categories
        .where((cat) => cat.type == _type && cat.parentId == null)
        .toList();

    _walletId ??= wallets.firstOrNull?.id;
    if (_categoryId == null || !matchingCats.any((e) => e.id == _categoryId)) {
      _categoryId = matchingCats.firstOrNull?.id;
    }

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing != null
                    ? 'EDIT JADWAL BERULANG'
                    : 'JADWAL BERULANG BARU',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ChoiceBtn(
                      label: 'PENGELUARAN',
                      selected: _type == 'expense',
                      onTap: () => setState(() {
                        _type = 'expense';
                        _categoryId = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ChoiceBtn(
                      label: 'PEMASUKAN',
                      selected: _type == 'income',
                      onTap: () => setState(() {
                        _type = 'income';
                        _categoryId = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              BauhausInput(
                label: 'JUDUL JADWAL',
                controller: _titleController,
                hintText: 'Contoh: Langganan Internet',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: c.surfaceCard,
                  border: Border.all(color: c.border, width: 2),
                ),
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    IdrCurrencyInputFormatter(),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'NOMINAL (RP)',
                    prefixText: 'Rp ',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('DOMPET & FREKUENSI', style: theme.textTheme.labelSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: wallets
                    .map((w) => _ChoiceBtn(
                          label: w.name.toUpperCase(),
                          selected: _walletId == w.id,
                          onTap: () => setState(() => _walletId = w.id),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const ['daily', 'weekly', 'monthly', 'yearly']
                    .map((f) => f)
                    .map((f) => _ChoiceBtn(
                          label: f.toUpperCase(),
                          selected: _frequency == f,
                          onTap: () => setState(() => _frequency = f),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: matchingCats
                    .map((cat) => _ChoiceBtn(
                          label: cat.name.toUpperCase(),
                          selected: _categoryId == cat.id,
                          onTap: () => setState(() => _categoryId = cat.id),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              BauhausButton(
                label: 'SIMPAN JADWAL',
                isLoading: _saving,
                onPressed: _saving
                    ? null
                    : () async {
                        final amount =
                            IdrFormatter.parseDigits(_amountController.text);
                        final title = _titleController.text.trim();
                        if (title.isEmpty ||
                            amount <= 0 ||
                            _walletId == null ||
                            _categoryId == null) {
                          return;
                        }
                        setState(() => _saving = true);
                        await ref
                            .read(recurringControllerProvider.notifier)
                            .save(
                              existingId: widget.existing?.id,
                              walletId: _walletId!,
                              categoryId: _categoryId!,
                              type: _type,
                              amount: amount,
                              title: title,
                              frequency: _frequency,
                              startDate:
                                  DateFormat('yyyy-MM-dd').format(_startDate),
                            );
                        if (context.mounted) Navigator.pop(context);
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceBtn extends StatelessWidget {
  const _ChoiceBtn({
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.secondaryYellow : c.surfaceCard,
          border: Border.all(color: c.border, width: 2),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? c.onSecondaryYellow : c.ink,
              ),
        ),
      ),
    );
  }
}
