import 'package:flutter/material.dart';
import 'package:invest_agent/widgets/charts/overlay_chart.dart';

import '../../model/chart_style.dart';
import '../../model/results/indicator/indicator_result.dart';
import '../../model/results/indicator/volume_result.dart';

class OverlayVolume extends OverlayChart {
  final VolumeResult _data;
  final Color upVolumeColor;
  final Color downVolumeColor;
  final double barWidth;

  OverlayVolume({
    super.overlayType = OverlayType.volume,
    super.chartStyle = ChartStyle.bars,
    required VolumeResult data,
    this.upVolumeColor = Colors.green,
    this.downVolumeColor = Colors.redAccent,
    this.barWidth = 3.0,
  }) : _data = data;

  @override
  List<BaseIndicatorValue> get data => _data.getPoints();

  @override
  void draw(Canvas canvas, Size size, OverlayContext ctx) {
    if (data.isEmpty) return;

    switch (chartStyle) {
      case ChartStyle.bars:
        _drawBarsStyle(canvas, size, ctx);
      case ChartStyle.line:
        _drawLineStyle(canvas, size, ctx);
      case _:
        break;
    }
  }

  void _drawBarsStyle(Canvas canvas, Size size, OverlayContext ctx) {
    final visibleData = _data.points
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

  void _drawLineStyle(Canvas canvas, Size size, OverlayContext ctx) {
    if (data.isEmpty) return;
    final visibleData = _data.points
        .where(
          (p) =>
              !p.dateTime.isBefore(ctx.startDate) &&
              !p.dateTime.isAfter(ctx.endDate),
        )
        .toList();
    if (visibleData.isEmpty) return;

    final paintUp = Paint()
      ..color = upVolumeColor
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.butt;

    final paintDown = Paint()
      ..color = downVolumeColor
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.butt;

    for (int i = 1; i < visibleData.length; ++i) {
      final prev = visibleData[i - 1];
      final curr = visibleData[i];
      final prevVol = prev.volume ?? 0.0;
      final currVol = curr.volume ?? 0.0;
      final Offset prevOffset = Offset(
        ctx.dateToPos(prev.dateTime, size),
        ctx.indicatorToPos(
          prevVol.abs(),
          size.height,
          _data.getMin(ctx.startDate, ctx.endDate),
          _data.getMax(ctx.startDate, ctx.endDate),
        ),
      );
      final Offset currOffset = Offset(
        ctx.dateToPos(curr.dateTime, size),
        ctx.indicatorToPos(
          currVol.abs(),
          size.height,
          _data.getMin(ctx.startDate, ctx.endDate),
          _data.getMax(ctx.startDate, ctx.endDate),
        ),
      );

      canvas.drawLine(
        prevOffset,
        currOffset,
        ((currVol >= prevVol) ? paintUp : paintDown),
      );
    }
  }
}
