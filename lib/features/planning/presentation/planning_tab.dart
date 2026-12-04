import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import 'widgets/bills_section.dart';
import 'widgets/budgets_section.dart';
import 'widgets/debts_section.dart';
import 'widgets/recurring_section.dart';
import 'widgets/savings_section.dart';

class PlanningTab extends StatefulWidget {
  const PlanningTab({super.key});

  @override
  State<PlanningTab> createState() => _PlanningTabState();
}

class _PlanningTabState extends State<PlanningTab> {
  int _sectionIndex = 0;

  static const _sections = [
    'ANGGARAN',
    'BERULANG',
    'TABUNGAN',
    'UTANG',
    'TAGIHAN',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(
              bottom: BorderSide(color: c.border, width: 2),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_sections.length, (i) {
                final active = _sectionIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _sectionIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active ? c.secondaryYellow : c.surfaceCard,
                        border: Border.all(color: c.border, width: 2),
                      ),
                      child: Text(
                        _sections[i],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: active ? c.onSecondaryYellow : c.ink,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _sectionIndex,
            children: const [
              BudgetsSection(),
              RecurringSection(),
              SavingsSection(),
              DebtsSection(),
              BillsSection(),
            ],
          ),
        ),
      ],
    );
  }
}
