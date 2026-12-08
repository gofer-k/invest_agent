import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invest_agent/model/cache_schema.dart';
import 'package:invest_agent/model/results/indicator/price_result.dart';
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
import '../../providers/time_intervals_session.dart';
import 'controllers/crosshair_controller.dart';
import 'interval_toolbar.dart';
import 'overlay_price_chart.dart';

class MultiChartView2 extends ConsumerStatefulWidget {
  final Cache featureConfig;
  final double chartHeight;
  final bool showCrosshair;
  final int prefixDomain;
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
    this.initialInterval = PeriodType.year,
    this.allowIntervalCustomization = true,
    this.onIntervalChanged,
    this.onIntervalsCustomized,
  });

  @override
  ConsumerState<MultiChartView2> createState() => _MultiChartView2State();
}

class _MultiChartView2State extends ConsumerState<MultiChartView2> {
  TimeController? _chartController;
  CrosshairController? _crosshairController;

  final ChartStyle _priceChartStyle = ChartStyle.line;
  Cache? _lastFeatureConfig;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(MultiChartView2 oldWidget) {
    super.didUpdateWidget(oldWidget);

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

    final sessionState = ref.watch(
      timeIntervalsSessionProvider(
        widget.initialInterval,
        widget.allowIntervalCustomization,
      ),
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
            periodType: sessionState.selectedPeriod,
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
            IntervalToolBar(
              controller: controller,
              allowIntervalCustomization: widget.allowIntervalCustomization,
              initialPeriod: widget.initialInterval,
            ),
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
