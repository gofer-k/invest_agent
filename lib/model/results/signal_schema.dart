import 'package:flutter/material.dart';
import 'package:invest_agent/model/asset_config.dart';
import 'package:invest_agent/model/cache_schema.dart';
import 'package:invest_agent/model/results/signals/death_cross_config.dart';

import '../chart_style.dart';
import '../indicator_schema.dart';

enum SignalType {
  deathCross("Death cross", "DC", ChartStyle.signal),
  goldenCross("Golden cross", "GC", ChartStyle.signal),
  undefined("Undefined", "UND", ChartStyle.signal);

  const SignalType(this.label, this.shortName, this.chartStyle);

  final String label;
  final String shortName;
  final ChartStyle chartStyle; // default displaying style

  @override
  String toString() => shortName;
}

enum SignalParams {
  assetId("assetId"),
  color('color'),
  id("id"),
  type("type");

  final String name;
  const SignalParams(this.name);
}

typedef SignalParameters = Set<Indicator>;

class SignalChart extends Cache {
  final int id;
  final AssetConfig asset;
  final Color markerColor;
  static int defaultId = 0;

  SignalChart({
    required this.id,
    required this.asset,
    required this.markerColor,
  }) : super.from([]);

  static SignalChart emptySignalChart() => SignalChart(
    id: SignalChart.defaultId,
    asset: AssetConfig.defaultAsset(),
    markerColor: Colors.tealAccent,
  );

  SignalChart copyWith({int? newId, AssetConfig? newAsset, Color? newColor}) {
    return SignalChart(
      id: newId ?? id,
      asset: newAsset ?? asset,
      markerColor: newColor ?? markerColor,
    );
  }

  @override
  factory SignalChart.from(Map<String, dynamic> item) {
    final id = item[SignalParams.id.name] as int? ?? defaultId;
    final jsonType = item[SignalParams.type.name] as String? ?? '';
    final jsonAsset = item[SignalParams.assetId.name] as int? ?? 0;
    final sigType = SignalType.values.firstWhere(
      (element) => element.shortName == jsonType,
      orElse: () => SignalType.undefined,
    );

    final jsonColor = item[SignalParams.color.name] as String;
    final hexString = jsonColor.replaceFirst('#', '');
    try {
      final color = Color(int.parse(hexString, radix: 16));
      return switch (sigType) {
        SignalType.deathCross => DeathCrossConfig.fromMap(
          id,
          AssetConfig.of(id: jsonAsset),
          color,
          item,
        ),
        // TODO: Handle this case.
        SignalType.goldenCross => throw UnimplementedError(),
        // TODO: Handle this case.
        SignalType.undefined => throw UnimplementedError(),
      };
    } catch (_) {
      return SignalChart.emptySignalChart();
    }
  }

  @override
  int getId() => id;

  @override
  Map<String, dynamic> toMap() => {
    SignalParams.id.name: id,
    SignalParams.assetId.name: asset.id,
    SignalParams.color.name: markerColor,
  };

  @override
  bool operator ==(Object other) =>
      (identical == other) ||
      (other is SignalChart &&
          id == other.id &&
          asset == other.asset &&
          markerColor == other.markerColor);

  @override
  int get hashCode => Object.hash(super.hashCode, id, asset, markerColor);

  @override
  List<Object?> get props => [id, asset, markerColor];
}
