import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invest_agent/model/cache_schema.dart';
import 'package:invest_agent/providers/trading_service.dart';
import 'package:invest_agent/widgets/charts/controllers/time_controller.dart';
import 'package:invest_agent/widgets/charts/indicator_overlay_taskbar.dart';
import 'package:invest_agent/widgets/charts/main_overlay_taskbar.dart';
import 'package:invest_agent/widgets/charts/overlay_ema.dart';
import 'package:invest_agent/widgets/charts/overlay_roc.dart';
import 'package:invest_agent/widgets/charts/sync_chart.dart';

import '../../model/asset_config.dart';
import '../../model/chart_style.dart';
import '../../model/indicator_schema.dart';
import '../../model/multi_chart_schema.dart';
import '../../model/period_type.dart';
import '../../model/results/analysis_respond.dart';
import '../../model/results/indicator/bollinger_bands_result.dart';
import '../../model/results/indicator/ema_result.dart';
import '../../model/results/indicator/kst_result.dart';
import '../../model/results/indicator/macd_result.dart';
import '../../model/results/indicator/price_result.dart';
import '../../model/results/indicator/roc_result.dart';
import '../../model/results/indicator/rsi_result.dart';
import '../../model/results/indicator/sma_result.dart';
import '../../providers/load_database_provider.dart';
import '../../providers/multi_chart_provider.dart';
import '../../providers/time_intervals_session.dart';
import '../dialogs/indicator_config_dialog.dart';
import 'controllers/crosshair_controller.dart';
import 'interval_toolbar.dart';
import 'overlay_bollinger_band.dart';
import 'overlay_chart.dart';
import 'overlay_kst.dart';
import 'overlay_macd.dart';
import 'overlay_price_chart.dart';
import 'overlay_rsi.dart';
import 'overlay_sma.dart';
import 'overlay_tooltip_marker.dart';

class MultiChartView extends ConsumerStatefulWidget {
  final IndexPrice priceData;
  final AssetConfig assetConfig;
  final double chartHeight;
  final bool showCrosshair;
  final int prefixDomain;
  final PeriodType initialInterval;
  final bool allowIntervalCustomization;

  const MultiChartView({
    super.key,
    required this.priceData,
    required this.assetConfig,
    required this.chartHeight,
    this.showCrosshair = true,
    this.prefixDomain = 20, // 20 days before visualize a result data.
    this.initialInterval = PeriodType.year,
    this.allowIntervalCustomization = true,
  });

  @override
  ConsumerState<MultiChartView> createState() => _MultiChartViewState();
}

class _MultiChartViewState extends ConsumerState<MultiChartView> {
  TimeController? _chartController;
  CrosshairController? _crosshairController;
  static final Indicator __defaultIndicator = Indicator.priceIndicator();

  Indicator _selectedIndicator = __defaultIndicator;
  late ChartStyle _selectedChartStyle;

  List<DateTime> _buildDomain(IndexPrice prices) {
    if (prices.priceData.length <= widget.prefixDomain) return const [];
    final domain = prices.dateTimeDomain(widget.prefixDomain);
    if (domain.isEmpty) return const [];
    return [domain.first, domain.last];
  }

  @override
  void initState() {
    super.initState();
    _selectedChartStyle = widget.priceData.style;
  }

  @override
  void didUpdateWidget(MultiChartView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.assetConfig != oldWidget.assetConfig) {
      _chartController?.dispose();
      _chartController = null;
      _crosshairController?.dispose();
      _crosshairController = null;
    }
  }

  @override
  void dispose() {
    _chartController?.dispose();
    _crosshairController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.priceData.priceData.isEmpty) {
      return Center(
        child: Text("No ${widget.assetConfig.symbol} available price data"),
      );
    }

    final displayedCharts = ref.watch(
      multiChartsByProvider(CacheKeyType.analysisCache, widget.assetConfig),
    );
    final mainAssetChart = displayedCharts.firstWhereOrNull(
      (chart) => chart.hasPriceChart,
    );

    for (var multiChart in displayedCharts) {
      _showResultErrorMessage(multiChart);
    }

    final sessionState = ref.watch(
      timeIntervalsSessionProvider(
        widget.initialInterval,
        widget.allowIntervalCustomization,
      ),
    );

    final timeIntervalNotifier = ref.read(
      timeIntervalsSessionProvider(
        widget.initialInterval,
        widget.allowIntervalCustomization,
      ).notifier,
    );

    if (_chartController == null) {
      _chartController?.dispose();
      _chartController = TimeController(
        periodType: sessionState.selectedPeriod,
        domain: _buildDomain(widget.priceData),
      );
      if (widget.showCrosshair && _crosshairController == null) {
        _crosshairController = CrosshairController();
      }
    }
    final controller = _chartController!;

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          IntervalToolBar(
            controller: controller,
            allowIntervalCustomization: widget.allowIntervalCustomization,
            initialPeriod: widget.initialInterval,
            onIntervalChanged: (PeriodType period) {
              _handlePeriod(mainAssetChart?.key, period);
            },
          ),
          for (var chart in displayedCharts)
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  _buildChart(chart, controller, currentChart: false),
                  if (chart.mainChart.mainChart)
                    Positioned(
                      top: 5,
                      left: 5,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        color: Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MainOverlayTaskbar(
                              asset: chart.hasPriceChart
                                  ? widget.assetConfig
                                  : null,
                              priceData: chart.hasPriceChart
                                  ? widget.priceData
                                  : null,
                              selectedIndicator: _selectedIndicator,
                              selectedPeriod: PeriodType.empty,
                              selectedChartStyle: _selectedChartStyle,
                              onPeriodChange: null,
                              onIndicatorChange: (Indicator newIndicator) {
                                if (newIndicator != _selectedIndicator) {
                                  showIndicator(context, newIndicator, (
                                    Indicator? indicator,
                                  ) {
                                    if (indicator != null) {
                                      _handleAddIndicator(
                                        chart,
                                        _selectedIndicator,
                                        indicator,
                                        timeIntervalNotifier,
                                      );
                                      // TODO: update current multi chart by an indicator
                                    }
                                  });
                                }
                              },
                              onChartStyleChange: chart.hasPriceChart
                                  ? (ChartStyle newChartStyle) async {
                                      if (newChartStyle !=
                                          _selectedChartStyle) {
                                        _handleChartStyle(chart, newChartStyle);
                                      }
                                    }
                                  : null,
                            ),
                            for (int i = 0; i < chart.charts.length; i++)
                              if (chart.charts[i].indicatorConfig.drawingType !=
                                  IndicatorType.price)
                                IndicatorOverlayTaskbar(
                                  indicator: chart.charts[i].indicatorConfig,
                                  onChange: () =>
                                      _handleIndicatorChange(i, chart),
                                  onDelete: () =>
                                      _handleDeleteIndicator(i, chart),
                                ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showResultErrorMessage(MultiChartConfig multiChartConfig) {
    for (var chart in multiChartConfig.charts) {
      ref.listen(
        indicatorResultProvider(
          prices: widget.priceData.priceData,
          indicator: chart.indicatorConfig,
        ),
        (previous, next) {
          next.whenOrNull(
            error: (error, stack) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Failed to load ${chart.indicatorConfig.name}: $error',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  backgroundColor: Colors.orange.shade800,
                  duration: const Duration(seconds: 3),
                ),
              );
            },
          );
        },
      );
    }
  }

  void _handlePeriod(MultiChartKey? multiChartKey, PeriodType period) {
    if (multiChartKey == null) return;
    ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .changePeriodType(multiChartKey, period);
  }

  void _handleChartStyle(MultiChartConfig multiChart, ChartStyle style) {
    setState(() {
      _selectedChartStyle = style;
    });
    ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .changeChartStyle(multiChart.key, style);
  }

  void _handleAddIndicator(
    MultiChartConfig currentConfig,
    Indicator oldIndicator,
    Indicator newIndicator,
    TimeIntervalsSession sessionState,
  ) {
    final List<ChartConfig> updatedCharts = List.from(currentConfig.charts);
    final existingIndex = updatedCharts.indexWhere(
      (c) => c.indicatorConfig.drawingType == oldIndicator.drawingType,
    );
    final newConfig = ChartConfig(
      indicatorConfig: newIndicator,
      chartStyle: _selectedChartStyle,
      mainChart: newIndicator.isMainChart(),
    );

    if (existingIndex != -1) {
      updatedCharts[existingIndex] = newConfig;
    } else {
      updatedCharts.add(newConfig);
    }

    final activeChartTitle = MultiChartConfig.generateTitleBy(
      (currentConfig.feature is AssetConfig)
          ? currentConfig.feature as AssetConfig?
          : null,
      newIndicator,
      sessionState.selectedPeriod,
      _selectedChartStyle,
    );

    final newChartConfig = currentConfig.copyWith(
      newId: newIndicator.isMainChart()
          ? MultiChartConfig.defaultId
          : currentConfig.id,
      newFeature: widget.assetConfig,
      newCharts: updatedCharts,
      newTitle: activeChartTitle,
    );

    if (newIndicator.isMainChart()) {
      ref
          .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
          .addEntry(newChartConfig);
    } else {
      ref
          .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
          .updateMultiChart(newChartConfig);
    }
    setState(() => _selectedIndicator = newIndicator);
  }

  void _handleDeleteIndicator(int index, MultiChartConfig currentConfig) {
    final chartToRemove = currentConfig.charts.elementAtOrNull(index);
    if (chartToRemove?.indicatorConfig.drawingType == IndicatorType.price) {
      return;
    }

    if (currentConfig.charts.length <= 1) {
      ref
          .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
          .deleteEntry(currentConfig);
    } else {
      final updatedCharts = List<ChartConfig>.from(currentConfig.charts)
        ..removeAt(index);
      ref
          .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
          .updateMultiChart(currentConfig.copyWith(newCharts: updatedCharts));
    }
    _selectedIndicator = __defaultIndicator;
  }

  void _handleIndicatorChange(int index, MultiChartConfig currentConfig) {
    showIndicator(context, currentConfig.charts[index].indicatorConfig, (
      Indicator? updateIndicator,
    ) {
      if (updateIndicator != null) {
        final formerIndicatorMainChart = currentConfig
            .charts[index]
            .indicatorConfig
            .isMainChart();
        final updatedIndicatorMainChart = updateIndicator.isMainChart();
        final List<ChartConfig> updatedCharts = List.from(currentConfig.charts);

        // currentConfig not changed main chart state
        if (formerIndicatorMainChart == updatedIndicatorMainChart) {
          final updateChart = currentConfig.charts[index].copyWith(
            newIndicatorConfig: updateIndicator,
            mainChart: updatedIndicatorMainChart,
          );
          updatedCharts[index] = updateChart;
          final updatedConfig = currentConfig.copyWith(
            newCharts: updatedCharts,
            newActiveChart: updatedIndicatorMainChart,
          );
          ref
              .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
              .updateMultiChart(updatedConfig);
        }
        // currentConfig changed main chart state
        else {
          // Migrate current indicator to the main one
          if (updatedIndicatorMainChart) {
            updatedCharts.removeAt(index);
            final shrinkConfig = currentConfig.copyWith(
              newCharts: updatedCharts,
              newActiveChart: formerIndicatorMainChart,
            );
            ref
                .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
                .updateMultiChart(shrinkConfig);

            final updatedIndicator = updateIndicator.copyWith(
              isMainChart: true,
            );
            ref
                .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
                .addEntry(
                  currentConfig.copyWith(
                    newId: MultiChartConfig.defaultId,
                    newTitle: MultiChartConfig.generateTitleBy(
                      currentConfig.feature as AssetConfig,
                      updateIndicator,
                      currentConfig.periodType,
                      currentConfig.mainChart.chartStyle,
                    ),
                    newCharts: [
                      ChartConfig(
                        mainChart: updatedIndicatorMainChart,
                        chartStyle: currentConfig.mainChart.chartStyle,
                        indicatorConfig: updatedIndicator,
                      ),
                    ],
                  ),
                );
          }
          // remove updated currentConfig with main chart from the cache
          else {
            ref
                .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
                .deleteEntry(currentConfig);
          }
        }
      }
    });
  }

  Widget _buildChart(
    MultiChartConfig chart,
    TimeController timeController, {
    required bool currentChart,
  }) {
    final mainChart = chart.mainChart;

    List<OverlayChart> availableOverlayCharts = [_showMainChart(mainChart)];
    for (var overlayChart in chart.overlayCharts) {
      if (overlayChart.indicatorConfig.drawingType != IndicatorType.price) {
        availableOverlayCharts.addAll(
          _showOverlayIndicatorCharts(overlayChart),
        );
      }
    }
    if (widget.showCrosshair) {
      availableOverlayCharts.add(
        OverlayTooltipMarker(
          overlayType: OverlayType.tooltipMarker,
          controller: _crosshairController!,
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        border: BoxBorder.all(
          color: currentChart ? Colors.blueGrey : Colors.transparent,
          width: 2.0,
        ),
      ),
      child: SyncChart(
        controller: timeController,
        crosshairController: _crosshairController,
        mainChartConfig: mainChart,
        minFunc: (startDate, endDate) => _getMinValue(
          mainChart.indicatorConfig,
          timeController.visibleStart,
          timeController.visibleEnd,
        ),
        maxFunc: (startDate, endDate) => _getMaxValue(
          mainChart.indicatorConfig,
          timeController.visibleStart,
          timeController.visibleEnd,
        ),
        overLayCharts: availableOverlayCharts,
      ),
    );
  }

  OverlayChart _showMainChart(ChartConfig chart) {
    if (!chart.mainChart) return EmptyOverlayChart();

    if (chart.indicatorConfig.drawingType == IndicatorType.price) {
      return OverlayPriceChart(
        data: widget.priceData,
        chartStyle: chart.chartStyle,
      );
    }
    return _showOverlayIndicatorChart(chart);
  }

  OverlayChart _showOverlayIndicatorChart(ChartConfig chart) {
    final indicatorResultAsync = ref.watch(
      indicatorResultProvider(
        prices: widget.priceData.priceData,
        indicator: chart.indicatorConfig,
      ),
    );

    return indicatorResultAsync.when(
      data: (result) {
        switch (result?.config.drawingType) {
          case IndicatorType.bollingerBands:
            final bbResult = result as BollingerBandsResult;
            final bbColors = bbResult.config.visibleIndicatorColors();
            return OverlayBollingerBand(
              data: bbResult.getPoints(),
              bollingerBandColors: bbColors,
            );
          case IndicatorType.ema:
            final emaResult = result as EmaResult;
            final emaColors = emaResult.config.visibleIndicatorColors();
            return OverlayExponentialMovingAverage(
              data: emaResult.getPoints(),
              emaColors: emaColors,
            );
          case IndicatorType.kst:
            final kstResult = result as KstResult;
            final kstColors = kstResult.config.visibleIndicatorColors();
            return OverlayKnowSureThing(
              data: kstResult.getPoints(),
              kstColors: kstColors,
            );
          case IndicatorType.macd:
            final macdResult = result as MacdResult;
            final macdColors = macdResult.config.visibleIndicatorColors();
            return OverlayMacd(
              data: macdResult.getPoints(),
              macdColors: macdColors,
            );
          case IndicatorType.sma:
            final smaResult = result as SmaResult;
            final smaColors = smaResult.config.visibleIndicatorColors();
            return OverlaySimpleMovingAverage(
              data: smaResult.getPoints(),
              smaColors: smaColors,
            );
          case IndicatorType.roc:
            final rocResult = result as RocResult;
            final rocColors = rocResult.config.visibleIndicatorColors();
            final lowBound = parseNum(
              Cache.getParameterValue(
                rocResult.config.parameters[RocParam.lowerLimit.name],
              ),
            );
            final upperBound = parseNum(
              Cache.getParameterValue(
                rocResult.config.parameters[RocParam.upperLimit.name],
              ),
            );
            return OverlayRoc(
              data: rocResult.getPoints(),
              rocColors: rocColors,
              lowerBound: lowBound,
              upperBound: upperBound,
            );
          case IndicatorType.rsi:
            final rsiResult = result as RsiResult;
            final rsiColors = rsiResult.config.visibleIndicatorColors();
            final lowBound = parseNum(
              Cache.getParameterValue(
                rsiResult.config.parameters[RsiParam.lowerLimit.name],
              ),
            );
            final upperBound = parseNum(
              Cache.getParameterValue(
                rsiResult.config.parameters[RsiParam.upperLimit.name],
              ),
            );
            final baseLevel = parseNum(
              Cache.getParameterValue(
                rsiResult.config.parameters[RsiParam.middleLimit.name],
              ),
            );
            return OverlayRsi(
              data: rsiResult.getPoints(),
              rsiColors: rsiColors,
              lowerBound: lowBound,
              upperBound: upperBound,
              baseLevel: baseLevel,
            );
          case _:
            return EmptyOverlayChart();
        }
      },
      error: (error, stackTrace) => EmptyOverlayChart(),
      loading: () => EmptyOverlayChart(),
    );
  }

  List<OverlayChart> _showOverlayIndicatorCharts(ChartConfig chart) {
    return [_showOverlayIndicatorChart(chart)];
  }

  double _getMaxValue(
    Indicator indicator,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (indicator.drawingType == IndicatorType.price) {
      return widget.priceData.getMax(startDate, endDate);
    }
    final notifier = ref.watch(tradingServiceProvider.notifier);
    return notifier.getMax(indicator, startDate: startDate, endDate: endDate) ??
        0.0;
  }

  double _getMinValue(
    Indicator indicator,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (indicator.drawingType == IndicatorType.price) {
      return widget.priceData.getMin(startDate, endDate);
    }
    final notifier = ref.watch(tradingServiceProvider.notifier);
    return notifier.getMin(indicator, startDate: startDate, endDate: endDate) ??
        0.0;
  }
}
