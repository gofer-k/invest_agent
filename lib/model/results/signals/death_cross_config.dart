import 'dart:ui';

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
 * "death_cross": {
		"visible":  {"value": "1", "edit": "1","type": "int","visible": "1"},
		"color": {"value":"#FFE6261F",  "edit": "1","type": "color","visible": "0"},
		"slow_window": {"value": "50", "edit": "1","type": "int","visible": "1"},
		"fast_window": {"value": "200", "edit": "1","type": "int","visible": "1"}
		}
 */
class DeathCrossConfig extends SignalChart {
  final int slow;
  final int fast;
  final IndicatorType indicatorType;
  static int defaultSlow = 200;
  static int defaultFast = 50;

  DeathCrossConfig({
    required super.markerColor,
    required this.slow,
    required this.fast,
    required this.indicatorType,
  });

  static DeathCrossConfig fromMap(
    IndicatorType indType,
    Map<String, dynamic> jsonMap,
  ) {
    final jsonMarkerColor = jsonMap[SignalParams.color] as String? ?? "";
    final slow = jsonMap[CrossParams.slow.name] as int? ?? defaultSlow;
    final fast = jsonMap[CrossParams.fast.name] as int? ?? defaultFast;
    return DeathCrossConfig(
      markerColor: SignalChart.colorOf(jsonMarkerColor),
      slow: slow,
      fast: fast,
      indicatorType: indType,
    );
  }

  @override
  DeathCrossConfig copyWith({
    Color? newColor,
    int? newSlow,
    int? newFast,
    IndicatorType? newIndicatorType,
  }) {
    return DeathCrossConfig(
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
