import 'dart:math';

import 'package:collection/collection.dart';
import 'package:invest_agent/model/chart_style.dart';
import 'package:invest_agent/model/results/indicator/indicator_result.dart';

import '../../indicator_schema.dart';
import '../../proto/generated/indicators.pb.dart' hide IndicatorType, Indicator;
import '../analysis_respond.dart';

enum VolumeParam {
  volume("volume"),
  window("window"),
  smooth("smooth"),
  smoothType("smooth_type"),
  zscore("score");

  final String name;

  const VolumeParam(this.name);
}

class Volume extends BaseIndicatorValue {
  final double? volume;
  final double? zscore;
  final int? window;
  final int? smooth;
  final IndicatorType smoothingType; // EMA/SMA

  Volume({
    required super.dateTime,
    this.window,
    this.smooth,
    this.smoothingType = IndicatorType.sma,
    this.volume,
    this.zscore,
  });

  static Volume? fromJson(DateTime dateTime, Map<String, dynamic> jsonMap) {
    final volume = parseNum(jsonMap[VolumeParam.volume.name]);
    final window = parseNum(jsonMap[VolumeParam.window.name])?.toInt();
    final smooth = parseNum(jsonMap[VolumeParam.smooth.name])?.toInt();
    final zscore = parseNum(jsonMap[VolumeParam.zscore.name]);
    final smoothType = IndicatorType.values.firstWhereOrNull(
      (v) => v.index == parseNum(jsonMap[VolumeParam.smoothType.name])?.toInt(),
    );
    if (volume == null && window == null && smooth == null) {
      return null;
    }
    return Volume(
      dateTime: dateTime,
      window: window,
      smooth: smooth,
      smoothingType: smoothType ?? IndicatorType.sma,
      volume: volume,
      zscore: zscore,
    );
  }

  Map<String, dynamic> toJson() => {
    VolumeParam.volume.name: volume,
    VolumeParam.window.name: window,
    VolumeParam.smooth.name: smooth,
    VolumeParam.smoothType.name: smoothingType.shortName,
  };
}

class VolumeResult extends BaseIndicatorResult {
  final List<Volume> points;

  VolumeResult({
    required super.style,
    required super.config,
    required this.points,
  });

  factory VolumeResult.fromProto(
    IndicatorSeries protoResult,
    IndicatorType type,
  ) {
    final style =
        ChartStyle.values.firstWhereOrNull(
          (e) => e.name == protoResult.chartStyle,
        ) ??
        ChartStyle.bars;
    final config = Indicator(
      id: protoResult.config.id,
      name: protoResult.config.name,
      type: type,
      parameters:
          protoResult.config.parameters.toProto3Json() as Map<String, dynamic>,
    );

    final points = protoResult.points
        .map((p) {
          return Volume.fromJson(p.dateTime.toDateTime(), p.values);
          //   window: p.values[VolumeParam.window.name]?.toInt(),
          //   smooth: p.values[VolumeParam.smooth.name]?.toInt(),
          //   smoothingType:
          //       IndicatorType.values.firstWhereOrNull(
          //         (e) => e.index == p.values[VolumeParam.smoothType.name]?.toInt(),
          //       ) ??
          //       IndicatorType.sma,
          //   volume: p.values[VolumeParam.volume.name] ?? 0.0,
          // );
        })
        .nonNulls
        .toList();
    return VolumeResult(style: style, config: config, points: points);
  }

  List<Volume> getPoints() => points;

  Iterable<Volume> _filterPoints(DateTime? start, DateTime? end) {
    if (start == null && end == null) return points;
    return points.where((p) {
      if (start != null && p.dateTime.isBefore(start)) return false;
      if (end != null && p.dateTime.isAfter(end)) return false;
      return true;
    });
  }

  @override
  double getMax(DateTime? startDate, DateTime? endDate) {
    final filtered = _filterPoints(startDate, endDate);
    return filtered.isEmpty
        ? 0
        : filtered.map((p) => p.volume ?? -double.infinity).reduce(max);
  }

  @override
  double getMin(DateTime? startDate, DateTime? endDate) {
    final filtered = _filterPoints(startDate, endDate);
    return filtered.isEmpty
        ? 0
        : filtered.map((p) => p.volume ?? double.infinity).reduce(min);
  }

  @override
  double get maxValue => points.isEmpty
      ? 0
      : points.map((p) => p.volume ?? double.negativeInfinity).reduce(max);

  @override
  double get minValue => points.isEmpty
      ? 0
      : points.map((p) => p.volume ?? double.infinity).reduce(min);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! VolumeResult) return false;
    return super == other && ListEquality().equals(points, other.points);
  }

  @override
  int get hashCode =>
      Object.hash(const ListEquality().hash(points), super.hashCode);
}
