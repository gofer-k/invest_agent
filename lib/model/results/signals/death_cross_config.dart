import 'dart:ui';

import 'package:invest_agent/model/asset_config.dart';
import 'package:invest_agent/model/results/signal_schema.dart';

import '../../indicator_schema.dart';

enum CrossParams {
  slow("slow"),
  fast("fast"),
  indicatorType("ind_type"),
  signalType("type");

  final String label;

  const CrossParams(this.label);
}

/*
 * Death/Golden cross signal json params format:
 * {
 *  "assetId": "23",
 *  "color": "#ff0000",
 *  "id": 1,
 *  "type": "DC",
 *  "slow": 200,
 *  "fast": 50,
 *  "ind_type": "SMA"
 */
class DeathCrossConfig extends SignalChart {
  final int slow;
  final int fast;
  final IndicatorType indicatorType;
  static int defaultSlow = 200;
  static int defaultFast = 50;

  DeathCrossConfig({
    required super.id,
    required super.asset,
    required super.markerColor,
    required this.slow,
    required this.fast,
    required this.indicatorType,
  });

  static DeathCrossConfig fromMap(
    int id,
    AssetConfig asset,
    Color markerColor,
    Map<String, dynamic> jsonMap,
  ) {
    final slow = jsonMap[CrossParams.slow.name] as int? ?? defaultSlow;
    final fast = jsonMap[CrossParams.fast.name] as int? ?? defaultFast;
    final jsonIndicatorType =
        jsonMap[CrossParams.indicatorType.name] as String?;
    final indicatorType = IndicatorType.values.firstWhere(
      (element) =>
          jsonIndicatorType != null && element.shortName == jsonIndicatorType,
      orElse: () => IndicatorType.undefined,
    );
    return DeathCrossConfig(
      id: id,
      asset: asset,
      markerColor: markerColor,
      slow: slow,
      fast: fast,
      indicatorType: indicatorType,
    );
  }

  @override
  DeathCrossConfig copyWith({
    int? newId,
    AssetConfig? newAsset,
    Color? newColor,
    int? newSlow,
    int? newFast,
    IndicatorType? newIndicatorType,
  }) {
    return DeathCrossConfig(
      id: newId ?? id,
      asset: newAsset ?? asset,
      markerColor: newColor ?? markerColor,
      slow: newSlow ?? slow,
      fast: newFast ?? fast,
      indicatorType: newIndicatorType ?? indicatorType,
    );
  }

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    CrossParams.signalType.name: SignalType.deathCross.shortName,
    CrossParams.slow.name: slow,
    CrossParams.fast.name: fast,
    CrossParams.indicatorType.name: indicatorType.shortName,
  };

  @override
  bool operator ==(Object other) =>
      (identical(this, other)) ||
      (other is DeathCrossConfig &&
          slow == other.slow &&
          fast == other.fast &&
          indicatorType == other.indicatorType &&
          super == other);

  @override
  int get hashCode => Object.hash(super.hashCode, slow, fast, indicatorType);

  @override
  List<Object?> get props => [
    ...super.props,
    slow,
    fast,
    indicatorType,
    SignalType.deathCross,
  ];
}
