import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../planning_providers.dart';

class BillsSection extends ConsumerWidget {
  const BillsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final billsAsync = ref.watch(billsControllerProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(billsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PENGINGAT TAGIHAN (#7)',
                style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
              ),
              BauhausButton(
                label: '+ TAGIHAN',
                expanded: false,
                variant: BauhausButtonVariant.secondary,
                onPressed: () => _openCreateBill(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          billsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => BauhausCard(child: Text('Error: $err')),
            data: (bills) {
              if (bills.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Belum ada pengingat tagihan. Tambahkan tagihan listrik, air, atau cicilan rutin.',
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }

              return Column(
                children: bills.map((bill) {
                  final (badgeLabel, badgeBg, badgeFg) =
                      _dueBadge(bill.dueDate, bill.isPaid, c);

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
                                  bill.title.toUpperCase(),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: c.ink,
                                  ),
                                ),
                              ),
                              BauhausBadge(
                                label: badgeLabel,
                                backgroundColor: badgeBg,
                                foregroundColor: badgeFg,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            IdrFormatter.format(bill.amount),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jatuh tempo: ${bill.dueDate}${bill.isRecurringMonthly ? " • Berulang Bulanan" : ""}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: BauhausButton(
                                  label: bill.isPaid
                                      ? 'DIBAYAR (KEMBALIKAN)'
                                      : 'TANDAI DIBAYAR',
                                  variant: bill.isPaid
                                      ? BauhausButtonVariant.outline
                                      : BauhausButtonVariant.tertiary,
                                  onPressed: () => ref
                                      .read(billsControllerProvider.notifier)
                                      .markPaid(bill.id),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => ref
                                    .read(billsControllerProvider.notifier)
                                    .deleteBill(bill.id),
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

  (String, Color, Color) _dueBadge(
    String dueStr,
    bool isPaid,
    BauhausColors c,
  ) {
    if (isPaid) return ('DIBAYAR', c.surfaceContainer, c.ink);
    final due = DateTime.tryParse(dueStr);
    if (due == null) return (dueStr, c.secondaryYellow, c.onSecondaryYellow);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(due.year, due.month, due.day);
    final diff = target.difference(today).inDays;

    if (diff < 0) return ('TERLAMBAT ${diff.abs()}H', c.primaryRed, Colors.white);
    if (diff == 0) return ('HARI INI', c.primaryRed, Colors.white);
    return ('H-$diff', c.secondaryYellow, c.onSecondaryYellow);
  }

  Future<void> _openCreateBill(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 3));
    bool recurringMonthly = true;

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
                      'PENGINGAT TAGIHAN BARU',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    BauhausInput(
                      label: 'JUDUL TAGIHAN',
                      controller: titleCtrl,
                      hintText: 'Contoh: Tagihan Listrik PLN',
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
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Ulangi otomatis setiap bulan',
                        style: Theme.of(ctx).textTheme.bodyMedium,
                      ),
                      value: recurringMonthly,
                      onChanged: (v) =>
                          setModalState(() => recurringMonthly = v),
                    ),
                    const SizedBox(height: 12),
                    BauhausButton(
                      label: 'SIMPAN TAGIHAN',
                      onPressed: () async {
                        final amount = IdrFormatter.parseDigits(amountCtrl.text);
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty || amount <= 0) return;
                        await ref
                            .read(billsControllerProvider.notifier)
                            .createBill(
                              title: title,
                              amount: amount,
                              dueDate: DateFormat('yyyy-MM-dd').format(dueDate),
                              isRecurringMonthly: recurringMonthly,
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
