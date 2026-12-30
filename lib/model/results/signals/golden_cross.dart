import 'dart:ui';

import 'package:invest_agent/model/results/signals/death_cross_config.dart';

import '../../indicator_schema.dart';
import '../signal_schema.dart';

/*
 * Golden cross signal json params format:
 * "golden_cross": {
		"visible":  {"value": "1", "edit": "1","type": "int","visible": "1"},
		"color": {"value":"#FFE6261F",  "edit": "1","type": "color","visible": "0"},
		"slow_window": {"value": "50", "edit": "1","type": "int","visible": "1"},
		"fast_window": {"value": "200", "edit": "1","type": "int","visible": "1"}
		}
 */
class GoldenCrossConfig extends DeathCrossConfig {
  GoldenCrossConfig({
    required super.markerColor,
    required super.slow,
    required super.fast,
    required super.indicatorType,
  });

  static GoldenCrossConfig fromMap(
    IndicatorType indType,
    Map<String, dynamic> jsonMap,
  ) {
    final slow =
        jsonMap[CrossParams.slow.name] as int? ?? DeathCrossConfig.defaultSlow;
    final fast =
        jsonMap[CrossParams.fast.name] as int? ?? DeathCrossConfig.defaultFast;
    final jsonColor = jsonMap[SignalParams.color] as String? ?? "";
    return GoldenCrossConfig(
      markerColor: SignalChart.colorOf(jsonColor),
      slow: slow,
      fast: fast,
      indicatorType: indType,
    );
  }

  @override
  GoldenCrossConfig copyWith({
    Color? newColor,
    int? newSlow,
    int? newFast,
    IndicatorType? newIndicatorType,
  }) {
    return GoldenCrossConfig(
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
