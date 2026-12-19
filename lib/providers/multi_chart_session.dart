import 'package:flutter/foundation.dart';
import 'package:invest_agent/model/chart_style.dart';
import 'package:invest_agent/model/indicator_schema.dart';
import 'package:invest_agent/model/multi_chart_schema.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/asset_config.dart';

part "multi_chart_session.g.dart";

typedef MultiCharts = Map<MultiChartKey, List<MultiChartConfig>>;

@immutable
class MultiChartSessionState {
  final ChartStyle drawingChartStyle;
  final MultiCharts multiCharts;
  final Indicator selectedIndicator;

  const MultiChartSessionState({
    this.multiCharts = const {},
    this.drawingChartStyle = ChartStyle.line,
    required this.selectedIndicator,
  });

  MultiChartSessionState copyWith({
    ChartStyle? newStyle,
    MultiCharts? newCharts,
    Indicator? newIndicator,
  }) {
    return MultiChartSessionState(
      drawingChartStyle: newStyle ?? drawingChartStyle,
      multiCharts: newCharts ?? multiCharts,
      selectedIndicator: newIndicator ?? selectedIndicator,
    );
  }
}

@riverpod
class MultiChartSession extends _$MultiChartSession {
  @override
  MultiChartSessionState build(
    MultiCharts? charts,
    Indicator? selectedIndicator,
  ) {
    return MultiChartSessionState(
      multiCharts: charts ?? {},
      selectedIndicator: selectedIndicator ?? Indicator.priceIndicator(),
    );
  }

  MultiCharts? get multiCharts => state.multiCharts;

  ChartStyle? get drawingChartStyle => state.drawingChartStyle;

  Indicator get selectedIndicator => state.selectedIndicator;

  void updateStyle(ChartStyle style) => state = state.copyWith(newStyle: style);

  bool updateMultiChartBy(MultiChartConfig multiChart, Indicator newIndicator) {
    // Update state.multiCharts's existing multi chart matching multiChart by ChartConfig with newIndicator
    // or add a new multi char with ChartConfig with newIndicator into state.multiCharts.
    final chartsList = state.multiCharts[multiChart.key] ?? [];

    // Find index of the matching multi-chart in the list
    final index = chartsList.indexWhere(
      (mc) => mc == multiChart || mc.id == multiChart.id,
    );

    final List<ChartConfig> updatedCharts;
    MultiChartConfig targetChart;

    if (index != -1) {
      targetChart = chartsList[index];
      updatedCharts = List.from(targetChart.charts);
    } else {
      targetChart = multiChart;
      updatedCharts = List.from(multiChart.charts);
    }

    final existingChartIndex = updatedCharts.indexWhere(
      (c) => c.indicatorConfig.type == state.selectedIndicator.type,
    );

    final newConfig = ChartConfig(
      indicatorConfig: newIndicator,
      chartStyle: state.drawingChartStyle,
      mainChart: newIndicator.isMainChart(),
    );

    if (existingChartIndex != -1) {
      updatedCharts[existingChartIndex] = newConfig;
    } else {
      updatedCharts.add(newConfig);
    }

    final chartTitle = MultiChartConfig.generateTitleBy(
      targetChart.feature is AssetConfig
          ? targetChart.feature as AssetConfig?
          : null,
      newIndicator,
      targetChart.periodType,
      state.drawingChartStyle,
    );

    final updatedMultiChartConfig = targetChart.copyWith(
      newId: newIndicator.isMainChart()
          ? MultiChartConfig.defaultId
          : targetChart.id,
      newFeature: targetChart.feature,
      newCharts: updatedCharts,
      newTitle: chartTitle,
    );

    final List<MultiChartConfig> newList;
    if (index != -1) {
      newList = [
        for (int i = 0; i < chartsList.length; i++)
          i == index ? updatedMultiChartConfig : chartsList[i],
      ];
    } else {
      newList = [...chartsList, updatedMultiChartConfig];
    }
    state = state.copyWith(
      newCharts: {...state.multiCharts, multiChart.key: newList},
    );

    state.copyWith(newIndicator: newIndicator);
    return true;
  }

  bool removeIndicatorChart(MultiChartConfig multiChart, ChartConfig chart) {
    if (chart.indicatorConfig.type == IndicatorType.price) return false;

    final chartsList = state.multiCharts[multiChart.key];
    if (chartsList == null) return false;

    // Find the index of the MultiChartConfig containing the target chart
    final multiChartIdx = chartsList.indexWhere(
      (mc) => mc.charts.any((c) => c == chart),
    );

    if (multiChartIdx == -1) return false;

    final targetChart = chartsList[multiChartIdx];
    final updatedCharts = List<ChartConfig>.from(targetChart.charts)
      ..remove(chart);

    final updatedMultiChart = targetChart.copyWith(newCharts: updatedCharts);

    // Replace the target chart at its index in the list
    final newList = [
      for (int i = 0; i < chartsList.length; i++)
        i == multiChartIdx ? updatedMultiChart : chartsList[i],
    ];

    // Assign the new state back to `state` so Riverpod / state notifier updates
    state = state.copyWith(
      newCharts: {...state.multiCharts, multiChart.key: newList},
    );
    return false;
  }

  MultiChartSessionState finalize() {
    return state;
  }
}
