import 'dart:developer';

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

  void _ensureDefaultChart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      log("_MultiChartViewState._ensureDefaultChart: start");
      if (!mounted) return;
      final res = ref
          .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
          .ensureDefaultChart(widget.assetConfig);
      log("_MultiChartViewState._ensureDefaultChart(mounted): $res return");
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedChartStyle = widget.priceData.style;
    log("_MultiChartViewState.initState");

    setState(() {
      _ensureDefaultChart();
    });
  }

  @override
  void didUpdateWidget(MultiChartView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.assetConfig != oldWidget.assetConfig) {
      _chartController?.dispose();
      _chartController = null;
      _crosshairController?.dispose();
      _crosshairController = null;
      log("didUpdateWidget");
      _ensureDefaultChart();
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

    final displayedChartsAsync = ref.watch(
      multiChartProvider(CacheKeyType.analysisCache),
    );
    return displayedChartsAsync.when(
      data: (notifierState) {
        final availableCharts = notifierState.cachedCharts
            .where((mc) => mc.key.featureId == widget.assetConfig.id)
            .toList();
        log(
          "_MultiChartViewState.build: availableCharts(${availableCharts.length}) ${widget.assetConfig.symbol}",
        );
        final mainAssetChart = availableCharts.isNotEmpty
            ? availableCharts.firstWhere((chart) => chart.hasPriceChart)
            : null;
        for (var multiChart in availableCharts) {
          _showResultErrorMessage(multiChart);
        }
        final timeIntervalNotifier = ref.watch(
          timeIntervalsSessionProvider(
            widget.initialInterval,
            widget.allowIntervalCustomization,
          ),
        );
        if (_chartController == null) {
          _chartController?.dispose();
          _chartController = TimeController(
            periodType: timeIntervalNotifier.selectedPeriod,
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
              for (var chart in availableCharts)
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
                                            ref,
                                            chart.key,
                                            widget.assetConfig,
                                            indicator,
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
                                            _handleChartStyle(
                                              chart,
                                              newChartStyle,
                                            );
                                          }
                                        }
                                      : null,
                                ),
                                for (int i = 0; i < chart.charts.length; i++)
                                  if (chart.charts[i].indicatorConfig.type !=
                                      IndicatorType.price)
                                    IndicatorOverlayTaskbar(
                                      indicator:
                                          chart.charts[i].indicatorConfig,
                                      onChange: () =>
                                          _handleIndicatorChange(ref, i, chart),
                                      onDelete: () => _handleDeleteIndicator(
                                        ref,
                                        chart.charts[i],
                                        chart,
                                      ),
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
      },
      error: (err, stack) => Center(
        child: Text("Error loading ${widget.assetConfig.symbol} charts: $err"),
      ),
      loading: () => Center(
        child: CircularProgressIndicator(
          semanticsLabel:
              "Preparing chart board for ${widget.assetConfig.symbol}",
        ),
      ),
    );
    // final mainAssetChart = displayedCharts.firstWhere(
    //   (chart) => chart.hasPriceChart,
    // );
    // for (var multiChart in displayedCharts) {
    //   _showResultErrorMessage(multiChart);
    // }
    // final sessionState = ref.watch(
    //   timeIntervalsSessionProvider(
    //     widget.initialInterval,
    //     widget.allowIntervalCustomization,
    //   ),
    // );
    // if (_chartController == null) {
    //   _chartController?.dispose();
    //   _chartController = TimeController(
    //     periodType: sessionState.selectedPeriod,
    //     domain: _buildDomain(widget.priceData),
    //   );
    //   if (widget.showCrosshair && _crosshairController == null) {
    //     _crosshairController = CrosshairController();
    //   }
    // }
    // final controller = _chartController!;
    // return Padding(
    //   padding: const EdgeInsets.all(10),
    //   child: Column(
    //     children: [
    //       IntervalToolBar(
    //         controller: controller,
    //         allowIntervalCustomization: widget.allowIntervalCustomization,
    //         initialPeriod: widget.initialInterval,
    //         onIntervalChanged: (PeriodType period) {
    //           _handlePeriod(mainAssetChart?.key, period);
    //         },
    //       ),
    //       for (var chart in displayedCharts)
    //         Expanded(
    //           flex: 5,
    //           child: Stack(
    //             children: [
    //               _buildChart(chart, controller, currentChart: false),
    //               if (chart.mainChart.mainChart)
    //                 Positioned(
    //                   top: 5,
    //                   left: 5,
    //                   child: Container(
    //                     padding: const EdgeInsets.all(5),
    //                     color: Colors.transparent,
    //                     child: Column(
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         MainOverlayTaskbar(
    //                           asset: chart.hasPriceChart
    //                               ? widget.assetConfig
    //                               : null,
    //                           priceData: chart.hasPriceChart
    //                               ? widget.priceData
    //                               : null,
    //                           selectedIndicator: _selectedIndicator,
    //                           selectedPeriod: PeriodType.empty,
    //                           selectedChartStyle: _selectedChartStyle,
    //                           onPeriodChange: null,
    //                           onIndicatorChange: (Indicator newIndicator) {
    //                             if (newIndicator != _selectedIndicator) {
    //                               showIndicator(context, newIndicator, (
    //                                 Indicator? indicator,
    //                               ) {
    //                                 if (indicator != null) {
    //                                   _handleAddIndicator(
    //                                     ref,
    //                                     chart.key,
    //                                     widget.assetConfig,
    //                                     indicator,
    //                                   );
    //                                   // TODO: update current multi chart by an indicator
    //                                 }
    //                               });
    //                             }
    //                           },
    //                           onChartStyleChange: chart.hasPriceChart
    //                               ? (ChartStyle newChartStyle) async {
    //                                   if (newChartStyle !=
    //                                       _selectedChartStyle) {
    //                                     _handleChartStyle(chart, newChartStyle);
    //                                   }
    //                                 }
    //                               : null,
    //                         ),
    //                         for (int i = 0; i < chart.charts.length; i++)
    //                           if (chart.charts[i].indicatorConfig.type !=
    //                               IndicatorType.price)
    //                             IndicatorOverlayTaskbar(
    //                               indicator: chart.charts[i].indicatorConfig,
    //                               onChange: () =>
    //                                   _handleIndicatorChange(ref, i, chart),
    //                               onDelete: () => _handleDeleteIndicator(
    //                                 ref,
    //                                 chart.charts[i],
    //                                 chart,
    //                               ),
    //                             ),
    //                       ],
    //                     ),
    //                   ),
    //                 ),
    //             ],
    //           ),
    //         ),
    //     ],
    //   ),
    // );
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

  Future<void> _handlePeriod(
    MultiChartKey? multiChartKey,
    PeriodType period,
  ) async {
    if (multiChartKey == null) return;
    ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .changePeriodType(multiChartKey, period);
  }

  Future<void> _handleChartStyle(
    MultiChartConfig multiChart,
    ChartStyle style,
  ) async {
    final res = await ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .changeChartStyle(multiChart.key, style);

    if (res) {
      setState(() => _selectedChartStyle = style);
    }
  }

  Future<void> _handleAddIndicator(
    WidgetRef ref,
    MultiChartKey multiChartKey,
    AssetConfig asset,
    Indicator newIndicator,
  ) async {
    final res = await ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .addIndicatorChart(multiChartKey, asset, newIndicator);
    if (res) {
      setState(() => _selectedIndicator = newIndicator);
    }
  }

  Future<void> _handleDeleteIndicator(
    WidgetRef ref,
    ChartConfig toRemoveChart,
    MultiChartConfig currentConfig,
  ) async {
    final res = await ref
        .read(multiChartProvider(CacheKeyType.analysisCache).notifier)
        .removeIndicatorChart(currentConfig, toRemoveChart);
    if (res) {
      setState(() => _selectedIndicator = __defaultIndicator);
    }
  }

  void _handleIndicatorChange(
    WidgetRef ref,
    int index,
    MultiChartConfig currentConfig,
  ) {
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
      if (overlayChart.indicatorConfig.type != IndicatorType.price) {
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

    if (chart.indicatorConfig.type == IndicatorType.price) {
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
        switch (result?.config.type) {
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
    if (indicator.type == IndicatorType.price) {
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
    if (indicator.type == IndicatorType.price) {
      return widget.priceData.getMin(startDate, endDate);
    }
    final notifier = ref.watch(tradingServiceProvider.notifier);
    return notifier.getMin(indicator, startDate: startDate, endDate: endDate) ??
        0.0;
  }
}
