import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:invest_agent/providers/time_intervals_session.dart';
import 'package:invest_agent/widgets/charts/controllers/time_controller.dart';

import '../../model/period_type.dart';
import '../../themes/app_themes.dart';
import '../utils/tap_button.dart';

class IntervalToolBar extends ConsumerStatefulWidget {
  final TimeController controller;
  final PeriodType initialPeriod;
  final bool allowIntervalCustomization;
  final ValueChanged<PeriodType>? onIntervalChanged;

  const IntervalToolBar({
    super.key,
    required this.controller,
    required this.allowIntervalCustomization,
    required this.initialPeriod,
    this.onIntervalChanged,
  });

  @override
  ConsumerState<IntervalToolBar> createState() => _IntervalToolBarState();
}

class _IntervalToolBarState extends ConsumerState<IntervalToolBar> {
  static final DateFormat _rangeDateFormat = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(
      timeIntervalsSessionProvider(
        widget.initialPeriod,
        widget.allowIntervalCustomization,
      ),
    );
    final notifier = ref.read(
      timeIntervalsSessionProvider(
        widget.initialPeriod,
        widget.allowIntervalCustomization,
      ).notifier,
    );

    final theme = Theme.of(context);
    final appTheme = theme.extension<AppTheme>();
    final accentColor = appTheme?.indicatorRate ?? theme.colorScheme.primary;
    final barColor =
        appTheme?.barColor ??
        (theme.brightness == Brightness.dark
            ? const Color(0xFF2B2D30)
            : const Color(0xFFF2F2F2));
    final borderColor = appTheme?.borderColor ?? theme.dividerColor;

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: barColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text(
                    'Interval:',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.75,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  for (final period in sessionState.intervals)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: TapButton(
                        label: period.label,
                        isSelected: period == sessionState.selectedPeriod,
                        accentColor: accentColor,
                        onTap: () {
                          notifier.setPeriod(period);
                          widget.controller.setPeriod(period);
                          widget.onIntervalChanged?.call(period);
                        },
                      ),
                    ),
                  if (widget.allowIntervalCustomization)
                    IconButton(
                      icon: const Icon(Icons.tune, size: 18),
                      tooltip: 'Customize intervals',
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      onPressed: () => _showCustomizeIntervalsDialog(notifier),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) {
              final startText = _rangeDateFormat.format(
                widget.controller.visibleStart,
              );
              final endText = _rangeDateFormat.format(
                widget.controller.visibleEnd,
              );
              return Text(
                '$startText – $endText',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCustomizeIntervalsDialog(TimeIntervalsSession notifier) async {
    final selected = Set<PeriodType>.from(notifier.availableIntervals);
    final updated = await showDialog<List<PeriodType>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Customize chart intervals'),
              content: SizedBox(
                width: 280,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final period in PeriodType.customizableIntervals)
                        CheckboxListTile(
                          dense: true,
                          title: Text(period.label),
                          value: selected.contains(period),
                          onChanged: (checked) {
                            if (checked == true) {
                              setDialogState(() => selected.add(period));
                            } else if (selected.length > 1) {
                              setDialogState(() => selected.remove(period));
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      selected
                        ..clear()
                        ..addAll(PeriodType.defaultChartIntervals);
                    });
                  },
                  child: const Text('Reset'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final ordered = PeriodType.customizableIntervals
                        .where(selected.contains)
                        .toList();
                    Navigator.of(dialogContext).pop(ordered);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || updated == null || updated.isEmpty) return;

    final nextPeriod = PeriodType.resolveSelectedPeriod(
      notifier.selectedPeriod,
      updated,
    );
    final periodChanged = nextPeriod != notifier.selectedPeriod;
    notifier.setCustomIntervals(updated);
    if (periodChanged) {
      notifier.setPeriod(nextPeriod);
      widget.controller.setPeriod(nextPeriod);
    }
  }
}
