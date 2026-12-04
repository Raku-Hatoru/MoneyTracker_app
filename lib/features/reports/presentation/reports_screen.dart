import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../../core/theme/bauhaus_widgets.dart';
import '../../../core/utils/bauhaus_icons.dart';
import '../../../core/utils/idr_formatter.dart';
import '../data/report_models.dart';
import '../data/report_repository.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _isYearly = false;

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
    final period = ref.watch(reportPeriodProvider);
    final reportAsync = _isYearly
        ? ref.watch(yearlyReportProvider)
        : ref.watch(monthlyReportProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(monthlyReportProvider);
        ref.invalidate(yearlyReportProvider);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Toggle Bulanan | Tahunan
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: c.border, width: 2.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isYearly = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      color: !_isYearly ? c.tertiaryBlue : c.surfaceCard,
                      alignment: Alignment.center,
                      child: Text(
                        'BULANAN',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: !_isYearly ? c.onTertiaryBlue : c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isYearly = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      color: _isYearly ? c.tertiaryBlue : c.surfaceCard,
                      alignment: Alignment.center,
                      child: Text(
                        'TAHUNAN',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: _isYearly ? c.onTertiaryBlue : c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Period Navigator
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
                  _isYearly
                      ? 'TAHUN ${period.year}'
                      : '${_months[period.month - 1]} ${period.year}',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: c.ink),
                  onPressed: () => _shiftPeriod(1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          reportAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => BauhausCard(child: Text('Gagal memuat: $err')),
            data: (report) {
              if (report == null) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // KPI Cards with vs Previous Period delta badges
                  Row(
                    children: [
                      Expanded(
                        child: _DeltaKpiCard(
                          label: 'PEMASUKAN',
                          amount: report.totalIncome,
                          delta: report.incomeDelta,
                          prevLabel: report.previousLabel,
                          accentColor: c.secondaryYellow,
                          invertGood: false,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DeltaKpiCard(
                          label: 'PENGELUARAN',
                          amount: report.totalExpense,
                          delta: report.expenseDelta,
                          prevLabel: report.previousLabel,
                          accentColor: c.primaryRed,
                          invertGood: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BauhausCard(
                    leftStripeColor: c.tertiaryBlue,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ARUS KAS BERSIH',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                            Text(
                              IdrFormatter.format(
                                report.netCashflow,
                                showPlusSign: true,
                              ),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: c.ink,
                              ),
                            ),
                          ],
                        ),
                        BauhausBadge(
                          label:
                              'HEMAT ${report.savingsRatePercent.toStringAsFixed(1)}%',
                          backgroundColor: c.secondaryYellow,
                          foregroundColor: c.onSecondaryYellow,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Yearly 12-Month Breakdown Chart & Wasteful/Thrifty Highlights
                  if (_isYearly && report.monthlyBreakdown.isNotEmpty) ...[
                    _YearlyBarChartCard(points: report.monthlyBreakdown),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (report.mostWastefulMonth != null)
                          Expanded(
                            child: BauhausCard(
                              showShadow: false,
                              leftStripeColor: c.primaryRed,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TERBOROS',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: c.primaryRed,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    report.mostWastefulMonth!.label
                                        .toUpperCase(),
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  Text(
                                    IdrFormatter.format(
                                      report.mostWastefulMonth!.expense,
                                    ),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (report.mostWastefulMonth != null &&
                            report.mostThriftyMonth != null)
                          const SizedBox(width: 10),
                        if (report.mostThriftyMonth != null)
                          Expanded(
                            child: BauhausCard(
                              showShadow: false,
                              leftStripeColor: c.tertiaryBlue,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TERHEMAT',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: c.tertiaryBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    report.mostThriftyMonth!.label
                                        .toUpperCase(),
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  Text(
                                    IdrFormatter.format(
                                      report.mostThriftyMonth!.net,
                                      showPlusSign: true,
                                    ),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Top Expense Categories with Previous Period Comparison Bars
                  Text(
                    'POS PENGELUARAN TERBESAR',
                    style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 8),
                  if (report.topCategories.isEmpty)
                    BauhausCard(
                      showShadow: false,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Belum ada pengeluaran di periode ini.',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else
                    ...report.topCategories.map((cat) {
                      final color = BauhausIcons.parseHex(
                        cat.colorHex,
                        fallback: c.primaryRed,
                      );
                      final maxRef = cat.amount > cat.previousAmount
                          ? cat.amount
                          : cat.previousAmount;
                      final currRatio =
                          maxRef > 0 ? cat.amount / maxRef : 0.0;
                      final prevRatio =
                          maxRef > 0 ? cat.previousAmount / maxRef : 0.0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BauhausCard(
                          showShadow: false,
                          borderWidth: 2,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cat.name.toUpperCase(),
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    _formatDeltaLabel(cat.deltaPercent),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${IdrFormatter.format(cat.amount)} (Sblm: ${IdrFormatter.format(cat.previousAmount)})',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: c.surfaceContainer,
                                  border: Border.all(color: c.border, width: 1),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: currRatio.clamp(0.0, 1.0),
                                  child: Container(color: color),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: c.surfaceContainer,
                                  border: Border.all(color: c.border, width: 1),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: prevRatio.clamp(0.0, 1.0),
                                  child: Container(
                                    color: c.inkMuted.withValues(alpha: 0.45),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),

                  // Top 5 Largest Transactions
                  Text(
                    'TRANSAKSI PENGELUARAN TERBESAR',
                    style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 8),
                  if (report.topTransactions.isEmpty)
                    BauhausCard(
                      showShadow: false,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Belum ada transaksi pengeluaran.',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else
                    ...report.topTransactions.map((tx) => Padding(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (tx.note?.isNotEmpty ?? false)
                                            ? tx.note!
                                            : (tx.category?.name ?? 'Pengeluaran'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${tx.transactionDate} • ${tx.category?.name ?? "-"}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  IdrFormatter.format(tx.amount),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: c.primaryRed,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _shiftPeriod(int delta) {
    final p = ref.read(reportPeriodProvider);
    if (_isYearly) {
      ref.read(reportPeriodProvider.notifier).state =
          (month: p.month, year: p.year + delta);
    } else {
      final dt = DateTime(p.year, p.month + delta);
      ref.read(reportPeriodProvider.notifier).state =
          (month: dt.month, year: dt.year);
    }
  }

  String _formatDeltaLabel(double? pct) {
    if (pct == null) return 'BARU';
    final sign = pct > 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(1)}%';
  }
}

class _DeltaKpiCard extends StatelessWidget {
  const _DeltaKpiCard({
    required this.label,
    required this.amount,
    required this.delta,
    required this.prevLabel,
    required this.accentColor,
    required this.invertGood,
  });

  final String label;
  final int amount;
  final DeltaMetricEntity delta;
  final String prevLabel;
  final Color accentColor;
  final bool invertGood;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final pct = delta.deltaPercent;
    final badgeText = pct == null
        ? 'BARU'
        : '${pct > 0 ? "+" : ""}${pct.toStringAsFixed(1)}%';

    return BauhausCard(
      showShadow: false,
      borderWidth: 2.5,
      leftStripeColor: accentColor,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
              ),
              BauhausBadge(
                label: badgeText,
                backgroundColor: c.surfaceContainer,
                foregroundColor: c.ink,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            IdrFormatter.format(amount),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 15,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'vs $prevLabel: ${IdrFormatter.format(delta.previous)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _YearlyBarChartCard extends StatelessWidget {
  const _YearlyBarChartCard({required this.points});

  final List<MonthlyBreakdownPoint> points;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    var maxY = 100000.0;
    for (final p in points) {
      if (p.income > maxY) maxY = p.income.toDouble();
      if (p.expense > maxY) maxY = p.expense.toDouble();
    }

    return BauhausCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GRAFIK 12 BULAN (MASUK VS KELUAR)',
            style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: maxY * 1.15,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: c.border, width: 2),
                    left: BorderSide(color: c.border, width: 2),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            points[idx].label[0].toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(points.length, (i) {
                  final p = points[i];
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 2,
                    barRods: [
                      BarChartRodData(
                        toY: p.income.toDouble(),
                        color: c.secondaryYellow,
                        width: 6,
                        borderRadius: BorderRadius.zero,
                      ),
                      BarChartRodData(
                        toY: p.expense.toDouble(),
                        color: c.primaryRed,
                        width: 6,
                        borderRadius: BorderRadius.zero,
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
}
