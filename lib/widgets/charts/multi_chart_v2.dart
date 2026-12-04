import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:invest_agent/model/cache_schema.dart';
import 'package:invest_agent/model/results/indicator/price_result.dart';
import 'package:invest_agent/themes/app_themes.dart';
import 'package:invest_agent/widgets/charts/controllers/time_controller.dart';
import 'package:invest_agent/widgets/charts/overlay_chart.dart';
import 'package:invest_agent/widgets/charts/overlay_tooltip_marker.dart';
import 'package:invest_agent/widgets/charts/sync_chart.dart';

import '../../model/chart_style.dart';
import '../../model/indicator_schema.dart';
import '../../model/multi_chart_schema.dart';
import '../../model/period_type.dart';
import '../../model/portfolio_schema.dart';
import '../../providers/portfolio_provider.dart';
import 'controllers/crosshair_controller.dart';
import 'overlay_price_chart.dart';

class MultiChartView2 extends ConsumerStatefulWidget {
  final Cache featureConfig;
  final double chartHeight;
  final bool showCrosshair;
  final int prefixDomain;
  final List<PeriodType> intervals;
  final PeriodType initialInterval;
  final bool allowIntervalCustomization;
  final ValueChanged<PeriodType>? onIntervalChanged;
  final ValueChanged<List<PeriodType>>? onIntervalsCustomized;

  const MultiChartView2({
    super.key,
    required this.featureConfig,
    required this.chartHeight,
    this.showCrosshair = true,
    this.prefixDomain = 20, // 20 days before visualize a result data.
    this.intervals = PeriodType.defaultChartIntervals,
    this.initialInterval = PeriodType.year,
    this.allowIntervalCustomization = true,
    this.onIntervalChanged,
    this.onIntervalsCustomized,
  });

  @override
  ConsumerState<MultiChartView2> createState() => _MultiChartView2State();
}

class _MultiChartView2State extends ConsumerState<MultiChartView2> {
  static final DateFormat _rangeDateFormat = DateFormat('yyyy-MM-dd');

  TimeController? _chartController;
  CrosshairController? _crosshairController;

  late List<PeriodType> _availableIntervals;
  late PeriodType _selectedPeriod;
  final ChartStyle _priceChartStyle = ChartStyle.line;
  Cache? _lastFeatureConfig;

  @override
  void initState() {
    super.initState();
    _availableIntervals = _sanitizeIntervals(widget.intervals);
    _selectedPeriod = _resolveSelectedPeriod(
      widget.initialInterval,
      _availableIntervals,
    );
  }

  List<PeriodType> _sanitizeIntervals(List<PeriodType> intervals) {
    final filtered = intervals
        .where((period) => period != PeriodType.empty)
        .toList();
    return filtered.isNotEmpty
        ? filtered
        : List<PeriodType>.from(PeriodType.defaultChartIntervals);
  }

  PeriodType _resolveSelectedPeriod(
    PeriodType candidate,
    List<PeriodType> available,
  ) {
    if (available.contains(candidate)) {
      return candidate;
    }
    return available.first;
  }

  @override
  void didUpdateWidget(MultiChartView2 oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!const ListEquality<PeriodType>().equals(
      widget.intervals,
      oldWidget.intervals,
    )) {
      _availableIntervals = _sanitizeIntervals(widget.intervals);
      if (!_availableIntervals.contains(_selectedPeriod)) {
        _selectedPeriod = _availableIntervals.first;
        _chartController?.setPeriod(_selectedPeriod);
      }
    }

    if (widget.initialInterval != oldWidget.initialInterval &&
        _availableIntervals.contains(widget.initialInterval) &&
        _selectedPeriod != widget.initialInterval) {
      _selectedPeriod = widget.initialInterval;
      _chartController?.setPeriod(_selectedPeriod);
    }

    if (widget.featureConfig != oldWidget.featureConfig) {
      _chartController?.dispose();
      _chartController = null;
      _crosshairController?.dispose();
      _crosshairController = null;
      _lastFeatureConfig = null;
    }
  }

  @override
  void dispose() {
    _chartController?.dispose();
    _crosshairController?.dispose();
    super.dispose();
  }

  void _selectPeriod(PeriodType period) {
    setState(() {
      _selectedPeriod = period;
    });
    _chartController?.setPeriod(period);
    widget.onIntervalChanged?.call(period);
  }

  Future<void> _showCustomizeIntervalsDialog() async {
    final selected = Set<PeriodType>.from(_availableIntervals);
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

    final nextPeriod = _resolveSelectedPeriod(_selectedPeriod, updated);
    final periodChanged = nextPeriod != _selectedPeriod;
    setState(() {
      _availableIntervals = updated;
      _selectedPeriod = nextPeriod;
    });
    if (periodChanged) {
      _chartController?.setPeriod(nextPeriod);
      widget.onIntervalChanged?.call(nextPeriod);
    }
    widget.onIntervalsCustomized?.call(List.unmodifiable(updated));
  }

  List<DateTime> _buildDomain(List<IndexPrice> prices) {
    DateTime? minDate;
    DateTime? maxDate;
    for (final price in prices) {
      if (price.priceData.length <= widget.prefixDomain) continue;
      final domain = price.dateTimeDomain(widget.prefixDomain);
      if (domain.isEmpty) continue;
      if (minDate == null || domain.first.isBefore(minDate)) {
        minDate = domain.first;
      }
      if (maxDate == null || domain.last.isAfter(maxDate)) {
        maxDate = domain.last;
      }
    }
    if (minDate == null || maxDate == null) {
      return const [];
    }
    return [minDate, maxDate];
  }

  String _assetLabelFor(
    PortfolioConfig portfolio,
    IndexPrice priceData,
    int index,
  ) {
    final allocations = portfolio.strategy?.getAssetAllocations() ?? const [];
    final assetId = priceData.priceData.isNotEmpty
        ? priceData.priceData.first.assetId
        : null;
    if (assetId != null) {
      for (final allocation in allocations) {
        if (allocation.asset.id == assetId) {
          return allocation.asset.symbol;
        }
      }
    }
    if (index >= 0 && index < allocations.length) {
      return allocations[index].asset.symbol;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = widget.featureConfig as PortfolioConfig;
    final pricesAsync = ref.watch(portfolioAssetsPriceDataProvider(portfolio));
    final priceIndicator = Indicator.priceIndicator();
    final priceChartConfig = ChartConfig(
      mainChart: true,
      chartStyle: _priceChartStyle,
      indicatorConfig: priceIndicator,
    );

    return pricesAsync.when(
      data: (prices) {
        if (prices.isEmpty) {
          return const Center(child: Text('No portfolio data available'));
        }

        final domain = _buildDomain(prices);
        if (domain.isEmpty) {
          return const Center(child: Text('No portfolio data available'));
        }

        if (_chartController == null ||
            _lastFeatureConfig != widget.featureConfig) {
          _chartController?.dispose();
          _chartController = TimeController(
            periodType: _selectedPeriod,
            domain: domain,
          );
          if (widget.showCrosshair && _crosshairController == null) {
            _crosshairController = CrosshairController();
          }
          _lastFeatureConfig = widget.featureConfig;
        }

        final controller = _chartController!;

        return Column(
          children: [
            _buildIntervalToolbar(context, controller),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableHeight = constraints.maxHeight > 0
                      ? constraints.maxHeight
                      : (widget.chartHeight > 0 ? widget.chartHeight : 300.0);
                  final itemHeight = prices.length == 1
                      ? availableHeight
                      : (availableHeight / prices.length).clamp(
                          240.0,
                          availableHeight,
                        );

                  return ListView.builder(
                    itemCount: prices.length,
                    itemBuilder: (context, index) {
                      final priceData = prices[index];
                      final assetLabel = _assetLabelFor(
                        portfolio,
                        priceData,
                        index,
                      );
                      final overlays = <OverlayChart>[
                        OverlayPriceChart(
                          data: priceData,
                          chartStyle: priceChartConfig.chartStyle,
                        ),
                        if (widget.showCrosshair &&
                            _crosshairController != null)
                          OverlayTooltipMarker(
                            overlayType: OverlayType.tooltipMarker,
                            controller: _crosshairController!,
                          ),
                      ];

                      return SizedBox(
                        height: itemHeight,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          child: priceData.priceData.isEmpty
                              ? Center(
                                  child: Text(
                                    assetLabel.isEmpty
                                        ? 'No price data available'
                                        : 'No price data available for $assetLabel',
                                  ),
                                )
                              : Stack(
                                  children: [
                                    SyncChart(
                                      controller: controller,
                                      crosshairController: _crosshairController,
                                      mainChartConfig: priceChartConfig,
                                      minFunc: (startDate, endDate) =>
                                          _getMinValue(
                                            priceData,
                                            controller.visibleStart,
                                            controller.visibleEnd,
                                          ),
                                      maxFunc: (startDate, endDate) =>
                                          _getMaxValue(
                                            priceData,
                                            controller.visibleStart,
                                            controller.visibleEnd,
                                          ),
                                      overLayCharts: overlays,
                                    ),
                                    if (assetLabel.isNotEmpty)
                                      Positioned(
                                        top: 8,
                                        left: 12,
                                        child: IgnorePointer(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              assetLabel,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color: Colors.white70,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      error: (err, stack) => Center(child: Text('Error: $err')),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildIntervalToolbar(
    BuildContext context,
    TimeController controller,
  ) {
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
                  for (final period in _availableIntervals)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: _IntervalButton(
                        label: period.label,
                        isSelected: period == _selectedPeriod,
                        accentColor: accentColor,
                        onTap: () => _selectPeriod(period),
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
                      onPressed: _showCustomizeIntervalsDialog,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final startText = _rangeDateFormat.format(
                controller.visibleStart,
              );
              final endText = _rangeDateFormat.format(controller.visibleEnd);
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

  double _getMaxValue(
    IndexPrice priceData,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    return priceData.getMax(startDate, endDate);
  }

  double _getMinValue(
    IndexPrice priceData,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    return priceData.getMin(startDate, endDate);
  }
}

class _IntervalButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _IntervalButton({
    required this.label,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected
                ? accentColor
                : theme.dividerColor.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? accentColor : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}
