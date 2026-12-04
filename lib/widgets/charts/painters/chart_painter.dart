import 'package:flutter/material.dart';
import 'package:invest_agent/widgets/charts/controllers/time_controller.dart';
import 'package:invest_agent/widgets/charts/overlay_chart.dart';

import '../../../utils/chart_utils.dart';

class ChartPainter extends CustomPainter {
  final TimeController controller;
  final List<OverlayChart> overlays;
  final double widthSideLabels;
  final DateTime visibleStart;
  final DateTime visibleEnd;

  ChartPainter({
    required this.controller,
    this.overlays = const [],
    this.widthSideLabels = 0.0,
  }) : visibleStart = controller.visibleStart,
       visibleEnd = controller.visibleEnd,
       super(repaint: controller);

  void _paintBackGround(Canvas canvas, Size size) {
    final paintBackGround = Paint()..color = const Color(0xFF222222);
    canvas.drawRect(Offset.zero & size, paintBackGround);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paintGrid = Paint()
      ..color = Colors.grey.shade800
      ..strokeWidth = 1.0;

    DateTime currTime = DateTime(
      controller.visibleStart.year,
      controller.visibleStart.month,
      controller.visibleStart.day,
    );
    final halfWidthSideLabels = widthSideLabels / 2.0;
    canvas.save();
    drawDatetimeIndicateLine(
      controller.visibleStart,
      controller.visibleEnd,
      currTime,
      (DateTime newTime) {
        final x =
            dateToPos(
              newTime,
              controller.visibleStart,
              controller.visibleEnd,
              size.width,
            ) +
            halfWidthSideLabels;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paintGrid);
      },
    );
    canvas.restore();
  }

  void _drawOverlays(Canvas canvas, Size size) {
    final ctx = OverlayContext(
      startDate: controller.visibleStart,
      endDate: controller.visibleEnd,
      dateToPos: (date, size) => dateToPos(
        date,
        controller.visibleStart,
        controller.visibleEnd,
        size.width,
      ),
      // priceToPos: (value, height) => valueToPos(currValue: value, min: results.minPrice, max: results.maxPrice, height: height),
      indicatorToPos: (value, height, min, max) =>
          valueToPos(currValue: value, min: min, max: max, height: height),
    );
    for (var overlay in overlays) {
      overlay.draw(canvas, size, ctx);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final snapDays = controller.visibleEnd
        .difference(controller.visibleStart)
        .inMilliseconds;
    if (snapDays <= 0 || size.width <= 0) return;

    // Define a rectangle for the clipping area
    final clipRect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Save the canvas state and apply the clip
    canvas.save();
    canvas.clipRect(clipRect);

    _paintBackGround(canvas, size);
    _paintGrid(canvas, size);
    _drawOverlays(canvas, size);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ChartPainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.visibleStart != visibleStart ||
        oldDelegate.visibleEnd != visibleEnd ||
        oldDelegate.overlays != overlays;
  }
}
