import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../../core/theme/bauhaus_widgets.dart';
import '../../../core/utils/bauhaus_icons.dart';
import '../../../core/utils/idr_formatter.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../transactions/presentation/quick_add_transaction_sheet.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../data/dashboard_models.dart';
import 'dashboard_provider.dart';

class DashboardTab extends ConsumerStatefulWidget {
  const DashboardTab({
    super.key,
    required this.session,
    required this.onViewAllTransactions,
    required this.onOpenPlanning,
  });

  final AuthSessionEntity session;
  final VoidCallback onViewAllTransactions;
  final VoidCallback onOpenPlanning;

  @override
  ConsumerState<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends ConsumerState<DashboardTab> {
  int _touchedPieIndex = -1;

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
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final wallets = ref.watch(walletsProvider);
    final period = ref.watch(dashboardPeriodProvider);
    final dashAsync = ref.watch(dashboardControllerProvider);

    final bank = wallets.where((w) => w.isBank).firstOrNull;
    final cash = wallets.where((w) => w.isCash).firstOrNull;
    final totalBalance = wallets.fold<int>(0, (s, w) => s + w.currentBalance);
    final data = dashAsync.valueOrNull;

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(walletsProvider.notifier).refresh();
        await ref.read(dashboardControllerProvider.notifier).refresh();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // 1. Hero Total Balance
          BauhausCard(
            leftStripeColor: c.tertiaryBlue,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOTAL BALANCE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.inkMuted,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const BauhausBadge(
                      label: 'IDR',
                      shape: BauhausBadgeShape.circle,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  IdrFormatter.format(totalBalance),
                  style: theme.textTheme.displayLarge?.copyWith(color: c.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  'BANK + TUNAI • ${widget.session.user.name.toUpperCase()}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. 2-Column Wallets (Bank & Tunai)
          Row(
            children: [
              Expanded(
                child: BauhausCard(
                  backgroundColor: c.secondaryYellow,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            (bank?.name ?? 'BANK').toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: c.onSecondaryYellow,
                            ),
                          ),
                          BauhausPrimitiveIcon(
                            shape: BauhausBadgeShape.square,
                            color: c.onSecondaryYellow,
                            borderColor: c.onSecondaryYellow,
                            size: 11,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        IdrFormatter.format(bank?.currentBalance ?? 0),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: c.onSecondaryYellow,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'TYPE: BANK',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.onSecondaryYellow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BauhausCard(
                  backgroundColor: c.primaryRed,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            (cash?.name ?? 'TUNAI').toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: c.onPrimaryRed,
                            ),
                          ),
                          BauhausPrimitiveIcon(
                            shape: BauhausBadgeShape.circle,
                            color: c.onPrimaryRed,
                            borderColor: c.onPrimaryRed,
                            size: 11,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        IdrFormatter.format(cash?.currentBalance ?? 0),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: c.onPrimaryRed,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'TYPE: CASH',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.onPrimaryRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3. Quick Month Switcher + Income vs Expense Cards
          BauhausCard(
            showShadow: false,
            borderWidth: 2.5,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: c.ink),
                  onPressed: () => _shiftPeriod(-1),
                ),
                Text(
                  'PERIODE ${_months[period.month - 1]} ${period.year}',
                  style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: c.ink),
                  onPressed: () => _shiftPeriod(1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: BauhausCard(
                  showShadow: false,
                  borderWidth: 2.5,
                  leftStripeColor: c.secondaryYellow,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PEMASUKAN',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        IdrFormatter.format(data?.totalIncome ?? 0),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 15,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BauhausCard(
                  showShadow: false,
                  borderWidth: 2.5,
                  leftStripeColor: c.primaryRed,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PENGELUARAN',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        IdrFormatter.format(data?.totalExpense ?? 0),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 15,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Quick Add Buttons
          Row(
            children: [
              Expanded(
                child: BauhausButton(
                  label: '+ PEMASUKAN',
                  variant: BauhausButtonVariant.secondary,
                  onPressed: () => showQuickAddTransactionSheet(
                    context,
                    initialType: 'income',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BauhausButton(
                  label: '- PENGELUARAN',
                  variant: BauhausButtonVariant.primary,
                  onPressed: () => showQuickAddTransactionSheet(
                    context,
                    initialType: 'expense',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4. 6-Month Trend Bar Chart (fl_chart customized to Bauhaus)
          if (data != null) ...[
            _TrendChartCard(trend: data.monthlyTrend),
            const SizedBox(height: 16),
            _CategoryDonutCard(
              shares: data.categoryBreakdown,
              touchedIndex: _touchedPieIndex,
              onTouchIndex: (idx) => setState(() => _touchedPieIndex = idx),
            ),
            const SizedBox(height: 16),

            // 5. Critical Budgets & Upcoming Bills
            if (data.criticalBudgets.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ANGGARAN KRITIS',
                    style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                  ),
                  GestureDetector(
                    onTap: widget.onOpenPlanning,
                    child: Text(
                      'KELOLA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.tertiaryBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...data.criticalBudgets.map((b) {
                final barColor = switch (b.alertLevel) {
                  'exceeded_100' => c.primaryRed,
                  'critical_90' => const Color(0xFFD95D39),
                  'warning_75' => c.secondaryYellow,
                  _ => c.tertiaryBlue,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BauhausCard(
                    showShadow: false,
                    borderWidth: 2,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              (b.category?.name ?? 'KATEGORI').toUpperCase(),
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              '${b.percentage.toStringAsFixed(0)}% (${IdrFormatter.format(b.spentAmount)})',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: c.surfaceContainer,
                            border: Border.all(color: c.border, width: 1.5),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (b.percentage / 100).clamp(0.0, 1.0),
                            child: Container(color: barColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            if (data.upcomingBills.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TAGIHAN TERDEKAT',
                    style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                  ),
                  GestureDetector(
                    onTap: widget.onOpenPlanning,
                    child: Text(
                      'LIHAT SEMUA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.tertiaryBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...data.upcomingBills.map((bill) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BauhausCard(
                      showShadow: false,
                      borderWidth: 2,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bill.title.toUpperCase(),
                                  style: theme.textTheme.labelMedium,
                                ),
                                Text(
                                  'Jatuh tempo: ${bill.dueDate}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            IdrFormatter.format(bill.amount),
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
            ],

            // 6. Recent Transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TRANSAKSI TERBARU',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                GestureDetector(
                  onTap: widget.onViewAllTransactions,
                  child: Text(
                    'LIHAT SEMUA',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.tertiaryBlue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (data.recentTransactions.isEmpty)
              BauhausCard(
                showShadow: false,
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Belum ada transaksi. Ketuk tombol + CATAT di kanan bawah.',
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              ...data.recentTransactions.map((tx) {
                final badgeColor = tx.isTransfer
                    ? c.tertiaryBlue
                    : BauhausIcons.parseHex(
                        tx.category?.colorHex ?? '#1C1B1B',
                        fallback: c.primaryRed,
                      );
                final title = tx.note != null && tx.note!.isNotEmpty
                    ? tx.note!
                    : (tx.isTransfer
                        ? '${tx.wallet?.name ?? "Bank"} → ${tx.destinationWallet?.name ?? "Tunai"}'
                        : (tx.category?.name ?? 'Transaksi'));
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BauhausCard(
                    showShadow: false,
                    borderWidth: 2,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: badgeColor,
                            border: Border.all(color: c.border, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            tx.isTransfer
                                ? Icons.swap_horiz
                                : BauhausIcons.resolve(
                                    tx.category?.icon ?? 'category',
                                  ),
                            size: 16,
                            color: badgeColor.computeLuminance() > 0.45
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${tx.transactionDate} • ${tx.wallet?.name ?? ""}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          tx.isTransfer
                              ? IdrFormatter.format(tx.amount)
                              : IdrFormatter.format(
                                  tx.isExpense ? -tx.amount : tx.amount,
                                  showPlusSign: tx.isIncome,
                                ),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: tx.isIncome ? c.tertiaryBlue : c.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ] else if (dashAsync.isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  void _shiftPeriod(int deltaMonths) {
    final p = ref.read(dashboardPeriodProvider);
    final dt = DateTime(p.year, p.month + deltaMonths);
    ref.read(dashboardPeriodProvider.notifier).state =
        (month: dt.month, year: dt.year);
  }
}

class _TrendChartCard extends StatelessWidget {
  const _TrendChartCard({required this.trend});

  final List<TrendPointEntity> trend;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    var maxVal = 100000.0;
    for (final pt in trend) {
      if (pt.income > maxVal) maxVal = pt.income.toDouble();
      if (pt.expense > maxVal) maxVal = pt.expense.toDouble();
    }

    return BauhausCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.border, width: 2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TREN 6 BULAN',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                Row(
                  children: [
                    _LegendBox(color: c.secondaryYellow, label: 'MASUK'),
                    const SizedBox(width: 8),
                    _LegendBox(color: c.primaryRed, label: 'KELUAR'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 185,
            child: BarChart(
              BarChartData(
                maxY: maxVal * 1.15,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: c.border.withValues(alpha: 0.25),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: c.border, width: 2.5),
                    left: BorderSide(color: c.border, width: 2),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => c.ink,
                    tooltipRoundedRadius: 0,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label = rodIndex == 0 ? 'Masuk' : 'Keluar';
                      return BarTooltipItem(
                        '$label\n${IdrFormatter.format(rod.toY.round())}',
                        theme.textTheme.labelSmall!.copyWith(color: c.surface),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (val, meta) => Text(
                        _compactIdr(val.toInt()),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: c.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= trend.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            trend[idx].label.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: c.ink,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(trend.length, (i) {
                  final pt = trend[i];
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: pt.income.toDouble(),
                        color: c.secondaryYellow,
                        width: 11,
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: c.border, width: 1.5),
                      ),
                      BarChartRodData(
                        toY: pt.expense.toDouble(),
                        color: c.primaryRed,
                        width: 11,
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: c.border, width: 1.5),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _compactIdr(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).round()}rb';
    }
    return '$amount';
  }
}

class _CategoryDonutCard extends StatelessWidget {
  const _CategoryDonutCard({
    required this.shares,
    required this.touchedIndex,
    required this.onTouchIndex,
  });

  final List<CategoryShareEntity> shares;
  final int touchedIndex;
  final ValueChanged<int> onTouchIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final selected =
        touchedIndex >= 0 && touchedIndex < shares.length
            ? shares[touchedIndex]
            : null;

    return BauhausCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.border, width: 2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PORSI PENGELUARAN KATEGORI',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                Text(
                  'KETUK GRAFIK',
                  style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (shares.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada pengeluaran di bulan ini.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            )
          else ...[
            SizedBox(
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 48,
                      sectionsSpace: 2,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            return;
                          }
                          onTouchIndex(
                            response.touchedSection!.touchedSectionIndex,
                          );
                        },
                      ),
                      sections: List.generate(shares.length, (i) {
                        final item = shares[i];
                        final isTouched = i == touchedIndex;
                        return PieChartSectionData(
                          value: item.amount.toDouble(),
                          color: BauhausIcons.parseHex(
                            item.colorHex,
                            fallback: c.primaryRed,
                          ),
                          radius: isTouched ? 48 : 40,
                          title: '${item.percentage.toStringAsFixed(0)}%',
                          titleStyle: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          borderSide: BorderSide(color: c.border, width: 2),
                        );
                      }),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selected != null
                            ? '${selected.percentage.toStringAsFixed(1)}%'
                            : '${shares.length} KAT',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: c.ink,
                        ),
                      ),
                      Text(
                        (selected?.name ?? 'KETUK PORSI').toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: c.inkMuted,
                        ),
                      ),
                      if (selected != null)
                        Text(
                          IdrFormatter.format(selected.amount),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.primaryRed,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(shares.length, (i) {
                final item = shares[i];
                final color = BauhausIcons.parseHex(
                  item.colorHex,
                  fallback: c.primaryRed,
                );
                return GestureDetector(
                  onTap: () => onTouchIndex(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: i == touchedIndex
                          ? c.secondaryYellow
                          : c.surfaceContainer,
                      border: Border.all(color: c.border, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            border: Border.all(color: c.border, width: 1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${item.name.toUpperCase()} (${item.percentage.toStringAsFixed(0)}%)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: i == touchedIndex
                                ? c.onSecondaryYellow
                                : c.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendBox extends StatelessWidget {
  const _LegendBox({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: c.border, width: 1.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 9,
                color: c.inkMuted,
              ),
        ),
      ],
    );
  }
}
