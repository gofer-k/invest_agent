import 'dart:ui';

import 'package:invest_agent/model/results/signals/death_cross_config.dart';

import '../../asset_config.dart';
import '../../indicator_schema.dart';
import '../signal_schema.dart';

class GoldenCrossConfig extends DeathCrossConfig {
  GoldenCrossConfig({
    required super.id,
    required super.asset,
    required super.markerColor,
    required super.slow,
    required super.fast,
    required super.indicatorType,
  });

  static GoldenCrossConfig fromMap(
    int id,
    AssetConfig asset,
    Color markerColor,
    Map<String, dynamic> jsonMap,
  ) {
    final slow =
        jsonMap[CrossParams.slow.name] as int? ?? DeathCrossConfig.defaultSlow;
    final fast =
        jsonMap[CrossParams.fast.name] as int? ?? DeathCrossConfig.defaultFast;
    final jsonIndicatorType =
        jsonMap[CrossParams.indicatorType.name] as String?;
    final indicatorType = IndicatorType.values.firstWhere(
      (element) =>
          jsonIndicatorType != null && element.shortName == jsonIndicatorType,
      orElse: () => IndicatorType.undefined,
    );
    return GoldenCrossConfig(
      id: id,
      asset: asset,
      markerColor: markerColor,
      slow: slow,
      fast: fast,
      indicatorType: indicatorType,
    );
  }

  @override
  GoldenCrossConfig copyWith({
    int? newId,
    AssetConfig? newAsset,
    Color? newColor,
    int? newSlow,
    int? newFast,
    IndicatorType? newIndicatorType,
  }) {
    return GoldenCrossConfig(
      id: newId ?? super.id,
      asset: newAsset ?? super.asset,
      markerColor: newColor ?? super.markerColor,
      slow: newSlow ?? super.slow,
      fast: newFast ?? super.fast,
      indicatorType: newIndicatorType ?? super.indicatorType,
    );
  }

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    CrossParams.signalType.name: SignalType.goldenCross.shortName,
  };

  @override
  List<Object?> get props => [
    ...super.props,
    slow,
    fast,
    SignalType.goldenCross,
  ];
}
