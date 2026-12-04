import 'package:flutter/foundation.dart';
import 'package:invest_agent/model/period_type.dart';

import '../../../utils/chart_utils.dart';

class TimeController extends ChangeNotifier {
  late DateTime visibleStart;
  late DateTime visibleEnd;
  DateTime minDomainStart;
  DateTime maxDomainEnd;
  PeriodType periodType;
  final List<DateTime> domain;

  TimeController({required this.periodType, required this.domain})
    : minDomainStart = domain.isNotEmpty ? domain.first : DateTime.now(),
      maxDomainEnd = domain.isNotEmpty ? domain.last : DateTime.now() {
    _resetVisibleRange();
  }

  void _resetVisibleRange() {
    final start = startDatetime(periodType, maxDomainEnd) ?? minDomainStart;
    visibleStart = start.isBefore(minDomainStart) ? minDomainStart : start;
    visibleEnd = maxDomainEnd;
  }

  void setPeriod(PeriodType newPeriod) {
    final targetStart =
        startDatetime(newPeriod, maxDomainEnd) ?? minDomainStart;
    final clampedStart = targetStart.isBefore(minDomainStart)
        ? minDomainStart
        : targetStart;
    if (periodType == newPeriod &&
        visibleStart == clampedStart &&
        visibleEnd == maxDomainEnd) {
      return;
    }
    periodType = newPeriod;
    visibleStart = clampedStart;
    visibleEnd = maxDomainEnd;
    notifyListeners();
  }

  Duration get visibleSpan => visibleEnd.difference(visibleStart);
  Duration get initialSpan =>
      periodSpan(periodType) ?? maxDomainEnd.difference(minDomainStart);

  void pan(Duration delta) {
    final span = visibleSpan;
    final newEnd = visibleEnd.add(delta);
    final newStart = visibleStart.add(delta);

    // clamp to data bounds
    if (newStart.isBefore(minDomainStart)) {
      visibleStart = minDomainStart;
      final clampedEnd = minDomainStart.add(span);
      visibleEnd = clampedEnd.isAfter(maxDomainEnd) ? maxDomainEnd : clampedEnd;
    } else if (newEnd.isAfter(maxDomainEnd)) {
      visibleEnd = maxDomainEnd;
      final clampedStart = maxDomainEnd.subtract(span);
      visibleStart = clampedStart.isBefore(minDomainStart)
          ? minDomainStart
          : clampedStart;
    } else {
      visibleStart = newStart;
      visibleEnd = newEnd;
    }
    notifyListeners();
  }

  void zoom(double factor, DateTime? anchor) {
    if (factor == 1.0 || factor <= 0) return;

    final currentSpan = visibleSpan.inMilliseconds;
    if (currentSpan <= 0) return;
    final newSpanMs = (currentSpan * (1 / factor)).round();
    if (newSpanMs <= 0) return;
    final newSpan = Duration(milliseconds: newSpanMs);
    final maxAllowedSpan = maxDomainEnd.difference(minDomainStart);
    final effectiveMaxSpan = initialSpan < maxAllowedSpan
        ? initialSpan
        : maxAllowedSpan;

    if (newSpan <= effectiveMaxSpan) {
      final center = anchor ?? visibleStart.add(visibleSpan ~/ 2);
      final ratio =
          (center.millisecondsSinceEpoch -
              visibleStart.millisecondsSinceEpoch) /
          currentSpan;
      final clampedRatio = ratio.clamp(0.0, 1.0);
      var newStart = center.subtract(
        Duration(milliseconds: (newSpanMs * clampedRatio).round()),
      );
      var newEnd = newStart.add(newSpan);

      if (newStart.isBefore(minDomainStart)) {
        newStart = minDomainStart;
        newEnd = minDomainStart.add(newSpan);
        if (newEnd.isAfter(maxDomainEnd)) newEnd = maxDomainEnd;
      } else if (newEnd.isAfter(maxDomainEnd)) {
        newEnd = maxDomainEnd;
        newStart = maxDomainEnd.subtract(newSpan);
        if (newStart.isBefore(minDomainStart)) newStart = minDomainStart;
      }

      visibleStart = newStart;
      visibleEnd = newEnd;
      notifyListeners();
    }
  }
}
