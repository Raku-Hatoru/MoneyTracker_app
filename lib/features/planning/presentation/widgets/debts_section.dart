import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../planning_providers.dart';

class DebtsSection extends ConsumerStatefulWidget {
  const DebtsSection({super.key});

  @override
  ConsumerState<DebtsSection> createState() => _DebtsSectionState();
}

class _DebtsSectionState extends ConsumerState<DebtsSection> {
  String _typeFilter = 'debt'; // 'debt' | 'receivable'
  String _statusFilter = 'all'; // 'all' | 'unpaid' | 'paid'

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final debtsAsync = ref.watch(debtsControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(debtsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: _TabPill(
                  label: 'UTANG SAYA',
                  active: _typeFilter == 'debt',
                  activeColor: c.primaryRed,
                  activeFg: c.onPrimaryRed,
                  onTap: () => setState(() => _typeFilter = 'debt'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TabPill(
                  label: 'PIUTANG',
                  active: _typeFilter == 'receivable',
                  activeColor: c.tertiaryBlue,
                  activeFg: c.onTertiaryBlue,
                  onTap: () => setState(() => _typeFilter = 'receivable'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatusFilterChip(
                  label: 'SEMUA',
                  selected: _statusFilter == 'all',
                  onTap: () => setState(() => _statusFilter = 'all'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StatusFilterChip(
                  label: 'BELUM LUNAS',
                  selected: _statusFilter == 'unpaid',
                  onTap: () => setState(() => _statusFilter = 'unpaid'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StatusFilterChip(
                  label: 'LUNAS',
                  selected: _statusFilter == 'paid',
                  onTap: () => setState(() => _statusFilter = 'paid'),
                ),
              ),
              const SizedBox(width: 8),
              BauhausButton(
                label: '+ CATAT',
                expanded: false,
                variant: BauhausButtonVariant.secondary,
                onPressed: () => _openCreateDebt(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tracker mandiri (1-ketuk Lunas, tidak memotong saldo dompet)',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          debtsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => BauhausCard(child: Text('Error: $err')),
            data: (items) {
              final filtered = items.where((d) {
                if (d.type != _typeFilter) return false;
                if (_statusFilter != 'all' && d.status != _statusFilter) {
                  return false;
                }
                return true;
              }).toList();

              if (filtered.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Belum ada catatan ${_typeFilter == "debt" ? "utang" : "piutang"} pada filter ini.',
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }

              return Column(
                children: filtered.map((debt) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BauhausCard(
                      showShadow: false,
                      borderWidth: 2.5,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  debt.partyName.toUpperCase(),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: c.ink,
                                  ),
                                ),
                              ),
                              BauhausBadge(
                                label: debt.isPaid ? 'LUNAS' : 'BELUM LUNAS',
                                backgroundColor: debt.isPaid
                                    ? c.tertiaryBlue
                                    : c.secondaryYellow,
                                foregroundColor: debt.isPaid
                                    ? Colors.white
                                    : c.onSecondaryYellow,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            IdrFormatter.format(debt.amount),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jatuh tempo: ${debt.dueDate}${debt.note != null ? " • ${debt.note}" : ""}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: BauhausButton(
                                  label: debt.isPaid
                                      ? 'BATALKAN LUNAS'
                                      : 'TANDAI LUNAS',
                                  variant: debt.isPaid
                                      ? BauhausButtonVariant.outline
                                      : BauhausButtonVariant.primary,
                                  onPressed: () => ref
                                      .read(debtsControllerProvider.notifier)
                                      .togglePaid(debt.id),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => ref
                                    .read(debtsControllerProvider.notifier)
                                    .deleteDebt(debt.id),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: c.primaryRed,
                                ),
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

  Future<void> _openCreateDebt(BuildContext context) {
    final partyCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Consumer(
          builder: (ctx, ref, _) {
            final c = ctx.bauhaus;
            return Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.border, width: 3),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _typeFilter == 'debt'
                          ? 'CATAT UTANG BARU'
                          : 'CATAT PIUTANG BARU',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    BauhausInput(
                      label: 'NAMA PIHAK',
                      controller: partyCtrl,
                      hintText: 'Contoh: Raka Pratama',
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceCard,
                        border: Border.all(color: c.border, width: 2),
                      ),
                      child: TextField(
                        controller: amountCtrl,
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
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dueDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setModalState(() => dueDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.surfaceCard,
                          border: Border.all(color: c.border, width: 2),
                        ),
                        child: Text(
                          'JATUH TEMPO: ${DateFormat('yyyy-MM-dd').format(dueDate)}',
                          style: Theme.of(ctx).textTheme.labelMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    BauhausInput(
                      label: 'CATATAN (OPSIONAL)',
                      controller: noteCtrl,
                    ),
                    const SizedBox(height: 16),
                    BauhausButton(
                      label: 'SIMPAN',
                      onPressed: () async {
                        final amount = IdrFormatter.parseDigits(amountCtrl.text);
                        final party = partyCtrl.text.trim();
                        if (party.isEmpty || amount <= 0) return;
                        await ref
                            .read(debtsControllerProvider.notifier)
                            .createDebt(
                              type: _typeFilter,
                              partyName: party,
                              amount: amount,
                              dueDate: DateFormat('yyyy-MM-dd').format(dueDate),
                              note: noteCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: active ? activeColor : c.surfaceCard,
          border: Border.all(color: c.border, width: 2.5),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: active ? activeFg : c.ink,
              ),
        ),
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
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
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.ink : c.surfaceCard,
          border: Border.all(color: c.border, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 9,
                color: selected ? c.surface : c.ink,
              ),
        ),
      ),
    );
  }
}
