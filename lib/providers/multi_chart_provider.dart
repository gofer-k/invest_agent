import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invest_agent/model/multi_chart_schema.dart';
import 'package:invest_agent/model/period_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/asset_config.dart';
import '../model/chart_style.dart';
import '../model/indicator_schema.dart';
import 'cache_notifier.dart';
import 'load_database_provider.dart';

part 'multi_chart_provider.g.dart';

@immutable
class MultiChartNotifierState {
  final List<MultiChartConfig> cachedCharts;

  const MultiChartNotifierState({this.cachedCharts = const []});

  MultiChartNotifierState copyWith({List<MultiChartConfig>? newCache}) {
    if (newCache == null) return this;
    return MultiChartNotifierState(cachedCharts: newCache);
  }

  List<MultiChartConfig> getItems() => cachedCharts;
}

@riverpod
class MultiChartNotifier extends _$MultiChartNotifier {
  static final _schema = MultiChartConfigSchema();

  MultiChartConfigSchema get schema => _schema;
  late String _dbPath;

  String get dbPath => _dbPath;

  List<MultiChartConfig> get charts => state.value?.cachedCharts ?? [];

  bool hasChart(MultiChartKey key) => charts.any((mc) => mc.key == key);

  MultiChartConfig? findChart(bool Function(MultiChartConfig) test) {
    try {
      return charts.firstWhere(test);
    } catch (_) {
      return null;
    }
  }

  Future<String> _getDbPath() async {
    if (!ref.mounted) return _dbPath;
    final path = await ref.read(
      loadDatabaseProvider(type ?? CacheKeyType.analysisCache).future,
    );
    if (ref.mounted) _dbPath = path;
    return _dbPath;
  }

  @override
  Future<MultiChartNotifierState> build([
    CacheKeyType? type,
    bool? keepAlive,
  ]) async {
    if (keepAlive == true) ref.keepAlive();

    final cacheKey = type ?? CacheKeyType.analysisCache;
    _dbPath = await ref.watch(loadDatabaseProvider(cacheKey).future);

    final items = await ref.watch(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        _dbPath,
      ).future,
    );

    log("MultiChartNotifierState.build multi charts (${items.length}) state");
    return MultiChartNotifierState(cachedCharts: items);
  }

  Future<List<MultiChartConfig>> fetchAll() async {
    if (!ref.mounted) return [];
    final path = await _getDbPath();
    if (!ref.mounted) return [];

    final items = await ref
        .read(
          cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
            _schema,
            path,
          ).notifier,
        )
        .fetchAll();

    if (!ref.mounted) return items;
    state = AsyncData(
      state.value?.copyWith(newCache: items) ??
          MultiChartNotifierState(cachedCharts: items),
    );
    return items;
  }

  Future<bool> addEntry(MultiChartConfig entry) async {
    if (!ref.mounted) return false;
    final path = await _getDbPath();
    if (!ref.mounted) return false;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.addEntry(entry);

    if (!ref.mounted) return false;
    final res = await fetchAll().then((value) => true, onError: (_) => false);
    return res;
  }

  Future<bool> updateMultiChart(MultiChartConfig entry) async {
    if (!ref.mounted) return false;
    final path = await _getDbPath();
    if (!ref.mounted) return false;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.updateEntry(entry);

    if (!ref.mounted) return false;
    final res = await fetchAll().then((value) => true, onError: (_) => false);
    return res;
  }

  Future<bool> deleteEntry(MultiChartConfig entry) async {
    if (!ref.mounted) return false;
    final path = await _getDbPath();
    if (!ref.mounted) return false;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.deleteEntry(entry);

    if (!ref.mounted) return false;
    final res = await fetchAll().then((value) => true, onError: (_) => false);
    return res;
  }

  Future<bool> clearAll() async {
    if (!ref.mounted) return false;
    final path = await _getDbPath();
    if (!ref.mounted) return false;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.clearAll();

    if (!ref.mounted) return false;
    final res = await fetchAll().then((value) => true, onError: (_) => false);
    return res;
  }

  Future<bool> changePeriodType(
    MultiChartKey key,
    PeriodType periodType,
  ) async {
    final toUpdateCharts = charts.where((multiChart) => multiChart.key == key);

    bool res = false;
    for (final chart in toUpdateCharts) {
      final newChart = chart.copyWith(newPeriodType: periodType);
      res = await updateMultiChart(newChart);
    }
    return res;
  }

  Future<bool> changeChartStyle(MultiChartKey key, ChartStyle style) async {
    final toUpdateCharts = charts.where((multiChart) => multiChart.key == key);

    bool res = false;
    for (final chart in toUpdateCharts) {
      if (chart.hasPriceChart) {
        final newMainChart = chart.mainChart.copyWith(drawingType: style);
        final mainChartIdx = chart.charts.indexWhere(
          (c) => c == chart.mainChart,
        );
        if (mainChartIdx != -1) {
          final updatedCharts = List<ChartConfig>.from(chart.charts);
          updatedCharts[mainChartIdx] = newMainChart;
          final newChart = chart.copyWith(newCharts: updatedCharts);
          res = await updateMultiChart(newChart);
        }
      }
    }
    return res;
  }

  Future<bool> addIndicatorChart(
    MultiChartKey key,
    AssetConfig? asset,
    Indicator toAddIndicator,
  ) async {
    if (toAddIndicator.type == IndicatorType.price) return false;

    final matchedMultiChart = findChart(
      (multiChart) => multiChart.key == key && multiChart.hasPriceChart,
    );

    if (toAddIndicator.isMainChart()) {
      final addMultiChart = MultiChartConfig.defaultMultiChart().copyWith(
        newFeature: matchedMultiChart?.feature,
        newActiveChart: true,
        newTitle: MultiChartConfig.generateTitleBy(
          asset,
          toAddIndicator,
          matchedMultiChart?.periodType,
          toAddIndicator.type.chartStyle,
        ),
        newCharts: [
          ChartConfig(
            indicatorConfig: toAddIndicator,
            chartStyle: toAddIndicator.type.chartStyle,
            mainChart: toAddIndicator.isMainChart(),
          ),
        ],
      );
      return await addEntry(addMultiChart);
    } else {
      final updatingMultiChart = matchedMultiChart?.copyWith(
        newTitle: MultiChartConfig.generateTitleBy(
          asset,
          toAddIndicator,
          matchedMultiChart.periodType,
          matchedMultiChart.mainChart.chartStyle,
        ),
        newCharts: [
          ...matchedMultiChart.charts,
          ChartConfig(
            indicatorConfig: toAddIndicator,
            chartStyle: toAddIndicator.type.chartStyle,
            mainChart: toAddIndicator.isMainChart(),
          ),
        ],
      );
      return updatingMultiChart != null
          ? await updateMultiChart(updatingMultiChart)
          : false;
    }
  }

  Future<bool> removeIndicatorChart(
    MultiChartConfig toUpdateMUtiChart,
    ChartConfig toRemoveChart,
  ) async {
    var res = false;
    if (toRemoveChart.indicatorConfig.type == IndicatorType.price) return res;

    if (toUpdateMUtiChart.charts.length == 1) {
      res = await deleteEntry(toUpdateMUtiChart);
    } else {
      final updatedCharts = List<ChartConfig>.from(toUpdateMUtiChart.charts)
        ..remove(toRemoveChart);
      res = await updateMultiChart(
        toUpdateMUtiChart.copyWith(newCharts: updatedCharts),
      );
    }
    return res;
  }

  AsyncValue<List<MultiChartConfig>> filterChartsBy(AssetConfig asset) {
    final key = MultiChartKey(
      featureId: asset.id,
      type: MultiChartFeatureType.asset,
    );
    if (!ref.mounted) return AsyncValue.data([]);

    log("multiChartProvider.filterChartsBy ${asset.symbol}");
    return AsyncValue.data(charts.where((mc) => mc.key == key).toList());
  }

  Future<bool> ensureDefaultChart(AssetConfig asset) async {
    // Wait for the AsyncNotifier build() to finish loading storage first
    await future;
    if (!ref.mounted) return false;

    final key = MultiChartKey(
      featureId: asset.id,
      type: MultiChartFeatureType.asset,
    );
    if (hasChart(key)) {
      log(
        "multiChartProvider.ensureDefaultChart: containing ${asset.symbol} cached multi chart.",
      );
      return true;
    }

    final priceAssetChart = MultiChartConfig.priceMultiChart(
      asset,
      PeriodType.year,
      ChartStyle.line,
    );
    log(
      "multiChartProvider.ensureDefaultChart: adding ${asset.symbol} default multi chart",
    );
    final res = await addEntry(priceAssetChart);
    final tmp = charts.where((mc) => mc.key == key).toList().length;
    log("multiChartProvider.ensureDefaultChart: added ${asset.symbol} $tmp");
    return res;
  }
}

@riverpod
List<MultiChartConfig> sortedMultiCharts(Ref ref, CacheKeyType? type) {
  final charts = ref.watch(
    multiChartProvider(type).select((s) => s.value?.cachedCharts),
  );
  if (charts == null) return const [];
  return charts.toList()..sort((a, b) => a.title.compareTo(b.title));
}

@riverpod
Future<void> removeMultiChartBy(
  Ref ref,
  CacheKeyType? type,
  AssetConfig asset,
) async {
  final charts =
      ref.read(multiChartProvider(type).select((s) => s.value?.cachedCharts)) ??
      const [];

  for (final chart in charts) {
    if (chart.feature.getId() == asset.id) {
      await ref.read(multiChartProvider(type).notifier).deleteEntry(chart);
    }
  }
}
