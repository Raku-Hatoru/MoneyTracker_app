import 'package:flutter/material.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../reports/presentation/reports_screen.dart';
import 'analytics_overview_screen.dart';
import 'calendar_heatmap_screen.dart';

class AnalyticsHubTab extends StatefulWidget {
  const AnalyticsHubTab({super.key});

  @override
  State<AnalyticsHubTab> createState() => _AnalyticsHubTabState();
}

class _AnalyticsHubTabState extends State<AnalyticsHubTab> {
  int _modeIndex = 0;

  static const _modes = [
    'ANALITIK',
    'LAPORAN',
    'HEATMAP & POLA',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(bottom: BorderSide(color: c.border, width: 2)),
          ),
          child: Row(
            children: List.generate(_modes.length, (i) {
              final active = _modeIndex == i;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == _modes.length - 1 ? 0 : 6),
                  child: GestureDetector(
                    onTap: () => setState(() => _modeIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: active ? c.secondaryYellow : c.surfaceCard,
                        border: Border.all(color: c.border, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _modes[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: active ? c.onSecondaryYellow : c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _modeIndex,
            children: const [
              AnalyticsOverviewScreen(),
              ReportsScreen(),
              CalendarHeatmapScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
