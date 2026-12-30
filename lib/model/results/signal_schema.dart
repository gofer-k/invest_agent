import 'package:flutter/material.dart';
import 'package:invest_agent/model/cache_schema.dart';

import '../chart_style.dart';

enum SignalType {
  deathCross("Death cross", "death_cross", ChartStyle.signal),
  goldenCross("Golden cross", "golden_cross", ChartStyle.signal),
  undefined("Undefined", "und", ChartStyle.signal);

  const SignalType(this.label, this.shortName, this.chartStyle);

  final String label;
  final String shortName;
  final ChartStyle chartStyle; // default displaying style

  @override
  String toString() => shortName;

  static SignalType of(String type) {
    return values.firstWhere(
      (elem) => elem.shortName == type,
      orElse: () => SignalType.undefined,
    );
  }
}

enum SignalParams {
  assetId("assetId"),
  color('color'),
  id("id"),
  type("type");

  final String name;

  const SignalParams(this.name);
}

class SignalChart extends Cache {
  final Color markerColor;

  SignalChart({required this.markerColor}) : super.from([]);

  static SignalChart emptySignalChart() =>
      SignalChart(markerColor: Colors.tealAccent);

  static Color colorOf(String colorStr) {
    final hexString = colorStr.replaceFirst('#', '');
    try {
      return Color(int.parse(hexString, radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }

  SignalChart copyWith({Color? newColor}) {
    return SignalChart(markerColor: newColor ?? markerColor);
  }

  @override
  int getId() => 0;

  @override
  Map<String, dynamic> toMap() => {SignalParams.color.name: markerColor};

  @override
  bool operator ==(Object other) =>
      (identical == other) ||
      (other is SignalChart &&
          runtimeType == other.runtimeType &&
          markerColor == other.markerColor);

  @override
  int get hashCode => Object.hash(super.hashCode, markerColor);

  @override
  List<Object?> get props => [markerColor];
}
