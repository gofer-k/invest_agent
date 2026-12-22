import 'package:flutter/material.dart';
import 'package:invest_agent/widgets/charts/overlay_chart.dart';

import '../../model/chart_style.dart';
import '../../model/results/indicator/indicator_result.dart';
import '../../model/results/indicator/volume_result.dart';

class OverlayVolume extends OverlayChart {
  final List<Volume> _data;
  final Color upVolumeColor;
  final Color downVolumeColor;
  final double barWidth;

  OverlayVolume({
    super.overlayType = OverlayType.volume,
    super.chartStyle = ChartStyle.bars,
    required List<Volume> data,
    this.upVolumeColor = Colors.green,
    this.downVolumeColor = Colors.redAccent,
    this.barWidth = 3.0,
  }) : _data = data;

  @override
  List<BaseIndicatorValue> get data => _data;

  @override
  void draw(Canvas canvas, Size size, OverlayContext ctx) {
    if (data.isEmpty) return;

    final visibleData = _data
        .where(
          (p) =>
              !p.dateTime.isBefore(ctx.startDate) &&
              !p.dateTime.isAfter(ctx.endDate),
        )
        .toList();
    if (visibleData.isEmpty) return;

    double maxVolume = visibleData
        .map((e) => e.volume ?? 0.0)
        .reduce((current, next) => current > next ? current : next);

    final paintUp = Paint()
      ..color = upVolumeColor
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.butt;

    final paintDown = Paint()
      ..color = downVolumeColor
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.butt;

    for (final price in visibleData) {
      final vol = price.volume ?? 0.0;

      final x = ctx.dateToPos(price.dateTime, size);
      final barHeight = (vol.abs() / maxVolume) * size.height * 0.75;
      final yTop = size.height - barHeight;
      final yBottom = size.height;

      canvas.drawLine(
        Offset(x, yTop),
        Offset(x, yBottom),
        vol.isNegative ? paintUp : paintDown,
      );
    }
  }
}
