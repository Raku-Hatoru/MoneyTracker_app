import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/bauhaus_icons.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../data/planning_models.dart';
import '../planning_providers.dart';

class SavingsSection extends ConsumerWidget {
  const SavingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final goalsAsync = ref.watch(savingsGoalsControllerProvider);

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(savingsGoalsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TARGET TABUNGAN (#5)',
                      style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
                    ),
                    Text(
                      'Tracker mandiri — tidak memotong saldo dompet',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              BauhausButton(
                label: '+ TARGET',
                expanded: false,
                variant: BauhausButtonVariant.secondary,
                onPressed: () => _openCreateGoal(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          goalsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => BauhausCard(child: Text('Error: $err')),
            data: (goals) {
              if (goals.isEmpty) {
                return BauhausCard(
                  showShadow: false,
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Belum ada target tabungan. Buat target dana darurat atau liburan Anda.',
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }
              return Column(
                children: goals.map((goal) {
                  final accent = BauhausIcons.parseHex(
                    goal.colorHex,
                    fallback: c.tertiaryBlue,
                  );
                  final ratio = (goal.progressPercent / 100).clamp(0.0, 1.0);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: BauhausCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  goal.name.toUpperCase(),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: c.ink,
                                  ),
                                ),
                              ),
                              BauhausBadge(
                                label:
                                    '${goal.progressPercent.toStringAsFixed(0)}%',
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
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
                              child: Container(color: accent),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${IdrFormatter.format(goal.currentAmount)} / ${IdrFormatter.format(goal.targetAmount)}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: c.ink,
                            ),
                          ),
                          if (goal.estimatedCompletionDate != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Estimasi tercapai: ${goal.estimatedCompletionDate}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: BauhausButton(
                                  label: '+ TAMBAH SETORAN MANUAL',
                                  variant: BauhausButtonVariant.tertiary,
                                  onPressed: () =>
                                      _openDepositSheet(context, goal),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => ref
                                    .read(savingsGoalsControllerProvider.notifier)
                                    .deleteGoal(goal.id),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: c.primaryRed,
                                ),
                              ),
                            ],
                          ),
                          if (goal.deposits.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: c.surfaceContainer,
                                border: Border.all(color: c.border, width: 1.5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RIWAYAT SETORAN (${goal.deposits.length})',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ...goal.deposits.take(3).map((d) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${d.depositDate}${d.note != null ? " • ${d.note}" : ""}',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                            Text(
                                              '+${IdrFormatter.format(d.amount)}',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: c.tertiaryBlue,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          ],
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

  Future<void> _openCreateGoal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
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
                  Text('TARGET TABUNGAN BARU',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  BauhausInput(
                    label: 'NAMA TARGET',
                    controller: nameCtrl,
                    hintText: 'Contoh: Dana Darurat',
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
                      controller: targetCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        IdrCurrencyInputFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'TARGET NOMINAL (RP)',
                        prefixText: 'Rp ',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  BauhausButton(
                    label: 'SIMPAN TARGET',
                    onPressed: () async {
                      final target = IdrFormatter.parseDigits(targetCtrl.text);
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty || target <= 0) return;
                      await ref
                          .read(savingsGoalsControllerProvider.notifier)
                          .createGoal(name: name, targetAmount: target);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openDepositSheet(
    BuildContext context,
    SavingsGoalEntity goal,
  ) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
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
                  Text('SETORAN: ${goal.name.toUpperCase()}',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: c.secondaryYellow,
                    child: Text(
                      'INFO: Setoran tabungan ini tidak memotong saldo dompet Bank maupun Tunai.',
                      style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                            color: c.onSecondaryYellow,
                          ),
                    ),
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
                        labelText: 'NOMINAL SETORAN (RP)',
                        prefixText: 'Rp ',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BauhausInput(
                    label: 'CATATAN (OPSIONAL)',
                    controller: noteCtrl,
                    hintText: 'Contoh: Sisihan gaji',
                  ),
                  const SizedBox(height: 16),
                  BauhausButton(
                    label: 'SIMPAN SETORAN',
                    onPressed: () async {
                      final amount = IdrFormatter.parseDigits(amountCtrl.text);
                      if (amount <= 0) return;
                      await ref
                          .read(savingsGoalsControllerProvider.notifier)
                          .addDeposit(
                            goalId: goal.id,
                            amount: amount,
                            depositDate: DateFormat('yyyy-MM-dd')
                                .format(DateTime.now()),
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
    );
  }
}
