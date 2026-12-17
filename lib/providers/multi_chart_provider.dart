import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invest_agent/model/multi_chart_schema.dart';
import 'package:invest_agent/model/period_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/asset_config.dart';
import '../model/chart_style.dart';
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

  Future<String> _getDbPath() async {
    if (!ref.mounted) return _dbPath;
    final path = await ref.read(
      loadDatabaseProvider(type ?? CacheKeyType.analysisCache).future,
    );
    if (ref.mounted) _dbPath = path;
    return _dbPath;
  }

  @override
  MultiChartNotifierState build([CacheKeyType? type, bool? keepAlive]) {
    if (keepAlive == true) ref.keepAlive();

    final pathAsync = ref.watch(
      loadDatabaseProvider(type ?? CacheKeyType.analysisCache),
    );

    // Use AsyncValue to check if we have a valid path
    return pathAsync.maybeWhen(
      data: (path) {
        _dbPath = path;
        final cacheAsync = ref.watch(
          cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
            _schema,
            path,
          ),
        );

        return MultiChartNotifierState(
          // cachedCharts: _filter(cacheAsync.value ?? const []),
          cachedCharts: cacheAsync.value ?? const [],
        );
      },
      orElse: () {
        _dbPath = "";
        return const MultiChartNotifierState();
      },
    );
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
    // state = state.copyWith(newCache: _filter(items));
    state = state.copyWith(newCache: items);
    return items;
  }

  Future<void> addEntry(MultiChartConfig entry) async {
    if (!ref.mounted) return;
    final path = await _getDbPath();
    if (!ref.mounted) return;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.addEntry(entry);

    if (!ref.mounted) return;
    await fetchAll();
  }

  Future<void> updateMultiChart(MultiChartConfig entry) async {
    if (!ref.mounted) return;
    final path = await _getDbPath();
    if (!ref.mounted) return;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.updateEntry(entry);

    if (!ref.mounted) return;
    await fetchAll();
  }

  Future<void> deleteEntry(MultiChartConfig entry) async {
    if (!ref.mounted) return;
    final path = await _getDbPath();
    if (!ref.mounted) return;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.deleteEntry(entry);

    if (!ref.mounted) return;
    await fetchAll();
  }

  Future<void> clearAll() async {
    if (!ref.mounted) return;
    final path = await _getDbPath();
    if (!ref.mounted) return;

    final notifier = ref.read(
      cacheProvider<MultiChartConfig, MultiChartConfigSchema>(
        _schema,
        path,
      ).notifier,
    );
    await notifier.clearAll();

    if (!ref.mounted) return;
    await fetchAll();
  }

  Future<void> changePeriodType(
    MultiChartKey key,
    PeriodType periodType,
  ) async {
    final toUpdateCharts = state.cachedCharts.where(
      (multiChart) => multiChart.key == key,
    );
    for (final chart in toUpdateCharts) {
      final newChart = chart.copyWith(newPeriodType: periodType);
      await updateMultiChart(newChart);
    }
  }

  Future<void> changeChartStyle(MultiChartKey key, ChartStyle style) async {
    final toUpdateCharts = state.cachedCharts.where(
      (multiChart) => multiChart.key == key,
    );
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
          await updateMultiChart(newChart);
        }
      }
    }
  }
}

@riverpod
List<MultiChartConfig> sortedMultiCharts(Ref ref, CacheKeyType? type) {
  final charts = ref.watch(
    multiChartProvider(type).select((s) => s.cachedCharts),
  );
  return charts.toList()..sort((a, b) => a.title.compareTo(b.title));
}

// TODO: Support MultiChartType values
@riverpod
List<MultiChartConfig> multiChartsBy(
  Ref ref,
  CacheKeyType? type,
  AssetConfig asset,
) {
  final chartsNotified = ref.watch(
    multiChartProvider(type).select((s) => s.cachedCharts),
  );
  final filteredCharts = chartsNotified
      .where(
        (chart) =>
            chart.key ==
            MultiChartKey(
              featureId: asset.id,
              type: MultiChartFeatureType.asset,
            ),
      )
      .map((chart) => chart.copyWith(newFeature: asset))
      .toList();
  if (filteredCharts.isNotEmpty) return filteredCharts;

  // Return a bare asset's multi chart
  ref
      .read(multiChartProvider(type).notifier)
      .addEntry(
        MultiChartConfig.priceMultiChart(
          asset,
          PeriodType.year,
          ChartStyle.line,
        ),
      );

  final charts = ref.read(multiChartProvider(type)).cachedCharts;
  return charts
      .where(
        (chart) =>
            chart.key ==
            MultiChartKey(
              featureId: asset.id,
              type: MultiChartFeatureType.asset,
            ),
      )
      .map((chart) => chart.copyWith(newFeature: asset))
      .toList();
}

// TODO: Support MultiChartType values
@riverpod
Future<void> removeMultiChartBy(
  Ref ref,
  CacheKeyType? type,
  AssetConfig asset,
) async {
  for (final chart in ref.read(
    multiChartProvider(type).select((s) => s.cachedCharts),
  )) {
    if (chart.feature.getId() == asset.id) {
      await ref.read(multiChartProvider(type).notifier).deleteEntry(chart);
    }
  }
}
