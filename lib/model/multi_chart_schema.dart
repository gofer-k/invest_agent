import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:invest_agent/model/asset_config.dart';
import 'package:invest_agent/model/portfolio_schema.dart';

import 'cache_schema.dart';
import 'chart_style.dart';
import 'drawing_schema.dart';
import 'indicator_schema.dart';
import 'period_type.dart';

// A list visual features
enum MultiChartFeatureType {
  empty(0),
  asset(1),
  indicator(2),
  portfolio(3),
  strategy(4);

  final int id;

  const MultiChartFeatureType(this.id);
}

class ChartConfig extends Cache {
  final bool mainChart;
  final bool visible;
  final ChartStyle chartStyle;
  final Indicator indicatorConfig; // price or indicator
  final List<DrawingFeature> drawingData; // the parent chart's drawing features

  ChartConfig({
    required this.mainChart,
    required this.chartStyle,
    this.visible = true,
    required this.indicatorConfig,
    this.drawingData = const [],
  }) : super.from([]);

  ChartConfig copyWith({
    bool? mainChart,
    ChartStyle? drawingType,
    bool? visible,
    Indicator? newIndicatorConfig,
    List<DrawingFeature>? drawingData,
  }) {
    return ChartConfig(
      mainChart: mainChart ?? this.mainChart,
      chartStyle: drawingType ?? chartStyle,
      visible: visible ?? this.visible,
      indicatorConfig: newIndicatorConfig ?? indicatorConfig,
      drawingData: drawingData ?? this.drawingData,
    );
  }

  @override
  factory ChartConfig.from(Map<String, dynamic> item) {
    final indicatorData = item['indicator'];
    Indicator? indicator;
    if (indicatorData is Map<String, dynamic> && indicatorData.isNotEmpty) {
      indicator = Indicator.fromMap(indicatorData);
    }

    final drawingData = (item['drawing_data'] as List<Object?>)
        .map((e) {
          final type = DrawingFeature.from(e as Map<String, dynamic>);
          if (type == null) return null;
          switch (type) {
            case DrawFeatureType.line:
              return LineFeature.from(e);
            case DrawFeatureType.rectangle:
              return RectangleFeature.from(e);
            case DrawFeatureType.label:
              return LabelFeature.from(e);
          }
        })
        .whereType<DrawingFeature>()
        .toList();

    return ChartConfig(
      mainChart: item["main_chart"] as bool,
      chartStyle: ChartStyle.values.firstWhere(
        (e) => e.name == item["drawing_type"] as String,
      ),
      visible: item["visible"] as bool,
      indicatorConfig: indicator ?? Indicator.emptyIndicator(),
      drawingData: drawingData,
    );
  }

  @override
  Map<String, dynamic> toMap() => {
    "main_chart": mainChart,
    "drawing_type": chartStyle.name,
    "visible": visible,
    "indicator": indicatorConfig.toMap(),
    "drawing_data": drawingData.map((e) => e.toMap()).toList(),
  };

  @override
  String toString() {
    return "${chartStyle.name}, [${indicatorConfig.toDetailedString()}]";
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChartConfig &&
          runtimeType == other.runtimeType &&
          mainChart == other.mainChart &&
          visible == other.visible &&
          chartStyle == other.chartStyle &&
          indicatorConfig == other.indicatorConfig;

  @override
  int get hashCode =>
      mainChart.hashCode ^
      visible.hashCode ^
      chartStyle.hashCode ^
      indicatorConfig.hashCode;

  @override
  List<Object?> get props => [mainChart, visible, chartStyle, indicatorConfig];

  @override
  int getId() => -1;
}

// -- Multi chart schema --
class MultiChartConfigSchema extends CacheSchema {
  static const String cacheName = "multi_chart";
  static const String sequenceName = "multi_chart_id_sequence";

  @override
  String get create =>
      '''
    CREATE TABLE IF NOT EXISTS $cacheName (
      id INTEGER PRIMARY KEY DEFAULT nextval('$sequenceName'),
      feature_id INTEGER,
      title TEXT NOT NULL UNIQUE,
      active_chart BOOLEAN DEFAULT FALSE,
      period_type TEXT,
      charts TEXT, -- JSON string,
      chart_type INTEGER -- MultiChartFeatureType
    );
  ''';

  @override
  String get createKey =>
      "CREATE SEQUENCE IF NOT EXISTS $sequenceName START 1;";

  @override
  String get deleteAll => "DELETE FROM $cacheName;";

  @override
  String deleteOne(Cache cache) =>
      "DELETE FROM $cacheName WHERE id = ${(cache as MultiChartConfig).id};";

  @override
  String get readAll => "SELECT * FROM $cacheName ORDER BY title;";

  @override
  String readOne(Cache cache) =>
      "SELECT * FROM $cacheName WHERE id = ${(cache as MultiChartConfig).id};";

  @override
  String saveOne(Cache cache) {
    final multiChart = cache as MultiChartConfig;
    return '''
      INSERT INTO $cacheName 
      VALUES (
      nextval('$sequenceName'),
      ${multiChart.feature.getId()},
      '${multiChart.title}',
      ${multiChart.activeChart},
      '${multiChart.periodType.name}',
      '${jsonEncode(multiChart.charts.map((e) => e.toMap()).toList())}',
      ${multiChart.chartType.id}
      ) ON CONFLICT(title) DO UPDATE SET
          charts = excluded.charts,
          period_type = excluded.period_type,
          feature_id = excluded.feature_id,
          active_chart = excluded.active_chart,
          chart_type = excluded.chart_type;
    ''';
  }

  @override
  String updateOne(Cache cache) {
    final multiChart = cache as MultiChartConfig;
    return '''
      UPDATE $cacheName
      SET title = '${multiChart.title}',
          feature_id = ${multiChart.feature.getId()},
          period_type = '${multiChart.periodType.name}',
          active_chart = ${multiChart.activeChart},
          charts = '${jsonEncode(multiChart.charts.map((e) => e.toMap()).toList())}',
          chart_type = ${multiChart.chartType.id}
      WHERE id = ${multiChart.id};
    ''';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MultiChartConfigSchema && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;
}

// All multi charts grouped by (a feature id,  multi chart type)
class MultiChartKey {
  final int featureId;
  final MultiChartFeatureType type;

  const MultiChartKey({required this.featureId, required this.type});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MultiChartKey &&
        other.featureId == featureId &&
        other.type == type;
  }

  @override
  int get hashCode => featureId.hashCode ^ type.hashCode;
}

class MultiChartConfig extends Cache {
  static int defaultId = -1;

  final int id;
  final bool activeChart;
  final String title; // Asset's name
  final List<ChartConfig> charts;
  final PeriodType periodType;
  final Cache feature;
  final MultiChartFeatureType chartType;

  MultiChartKey get key =>
      MultiChartKey(featureId: feature.getId(), type: chartType);

  ChartConfig get mainChart => charts.firstWhere((e) => e.mainChart);

  List<ChartConfig> get overlayCharts =>
      charts.where((e) => !e.mainChart).toList();

  bool get hasPriceChart =>
      charts.isNotEmpty &&
      charts.firstWhere((e) => e.mainChart).indicatorConfig.type ==
          IndicatorType.price;

  MultiChartConfig({
    required this.id,
    required this.title,
    required this.feature,
    required this.chartType,
    this.charts = const [],
    this.activeChart = false,
    this.periodType = PeriodType.year,
  }) : super.from([]);

  MultiChartConfig copyWith({
    int? newId,
    bool? newActiveChart,
    String? newTitle,
    Cache? newFeature,
    PeriodType? newPeriodType,
    List<ChartConfig>? newCharts,
  }) {
    MultiChartFeatureType? newChartTYpe;
    if (newFeature != null) {
      if (newFeature is AssetConfig) {
        newChartTYpe = MultiChartFeatureType.asset;
      } else if (newFeature is PortfolioConfig) {
        newChartTYpe = MultiChartFeatureType.portfolio;
      }
    }

    return MultiChartConfig(
      id: newId ?? id,
      title: newTitle ?? title,
      feature: newFeature ?? feature,
      activeChart: newActiveChart ?? activeChart,
      periodType: newPeriodType ?? periodType,
      charts: newCharts ?? charts,
      chartType: newChartTYpe ?? chartType,
    );
  }

  @override
  factory MultiChartConfig.from(List<Object?> item) {
    if (item.length > 6) {
      final List<dynamic> jsonCharts = jsonDecode(item[5] as String);
      final jsonFeatureId = item[1] as int;
      final activeChart = item.length > 5 ? item[3] as bool : false;
      final multiChartTypeIdx = (item[6] as int).clamp(
        0,
        MultiChartFeatureType.values.length,
      );
      final multiChartType = MultiChartFeatureType.values[multiChartTypeIdx];
      final feature = switch (multiChartType) {
        MultiChartFeatureType.asset => AssetConfig.of(id: jsonFeatureId),
        MultiChartFeatureType.portfolio => PortfolioConfig.of(jsonFeatureId),
        _ => AssetConfig.of(id: jsonFeatureId),
      };

      return MultiChartConfig(
        id: item[0] as int,
        feature: feature,
        activeChart: activeChart,
        title: item[2] as String,
        periodType: PeriodType.values.firstWhere(
          (e) => e.name == item[4] as String,
        ),
        charts: jsonCharts.map((e) {
          final map = e as Map<String, dynamic>;
          return ChartConfig.from(map);
        }).toList(),
        chartType: multiChartType,
      );
    }
    return defaultMultiChart();
  }

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'feature_id': feature.getId(),
    'chart_type': chartType,
    'title': title,
    "active_chart": activeChart,
    'period_type': periodType.name,
    'charts': charts.map((e) => e.toMap()).toList(),
  };

  @override
  String toString() => "$title, ${feature.toString()}, $periodType, [$charts]";

  static MultiChartConfig defaultMultiChart({AssetConfig? asset}) =>
      MultiChartConfig(
        id: defaultId,
        title: '',
        periodType: PeriodType.year,
        charts: [],
        feature: asset ?? AssetConfig.defaultAsset(),
        chartType: MultiChartFeatureType.asset,
      );

  static MultiChartConfig priceMultiChart(
    AssetConfig asset,
    PeriodType periodType,
    ChartStyle chartStyle,
  ) => MultiChartConfig(
    id: defaultId,
    title: generateTitleBy(asset, null, periodType, chartStyle),
    periodType: periodType,
    activeChart: true,
    charts: [
      ChartConfig(
        mainChart: true,
        chartStyle: chartStyle,
        indicatorConfig: Indicator.priceIndicator(),
      ),
    ],
    feature: asset,
    chartType: MultiChartFeatureType.asset,
  );

  static String generateTitleBy(
    AssetConfig? newAsset,
    Indicator? newIndicator,
    PeriodType? newPeriodType,
    ChartStyle? newChartStyle,
  ) {
    final assetName = newAsset != null ? "${newAsset.symbol} - " : '';
    final periodType = newPeriodType != null ? "${newPeriodType.name} - " : '';
    final chartStyle = newChartStyle != null ? newChartStyle.name : '';
    final indicatorName =
        newIndicator != null && newIndicator.type != IndicatorType.price
        ? newIndicator.name
        : '';
    return '$assetName $periodType $chartStyle $indicatorName';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MultiChartConfig &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          activeChart == other.activeChart &&
          feature == other.feature &&
          title == other.title &&
          periodType == other.periodType &&
          chartType == other.chartType &&
          const ListEquality().equals(charts, other.charts);

  @override
  int get hashCode => Object.hash(
    id,
    activeChart,
    feature,
    title,
    periodType,
    chartType,
    const ListEquality().hash(charts),
  );

  @override
  List<Object?> get props => [
    id,
    activeChart,
    feature,
    title,
    periodType,
    chartType,
    charts,
  ];

  @override
  int getId() => id;
}
