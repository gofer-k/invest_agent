import 'package:flutter/cupertino.dart';
import 'package:invest_agent/model/period_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'time_intervals_session.g.dart';

@immutable
class TimeIntervalsSessionState {
  final PeriodType selectedPeriod;
  final Set<PeriodType> intervals;

  const TimeIntervalsSessionState({
    required this.selectedPeriod,
    required this.intervals,
  });

  TimeIntervalsSessionState copyWith({
    PeriodType? selectedPeriod,
    Set<PeriodType>? intervals,
  }) {
    return TimeIntervalsSessionState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      intervals: intervals ?? this.intervals,
    );
  }
}

@riverpod
class TimeIntervalsSession extends _$TimeIntervalsSession {
  PeriodType get selectedPeriod => state.selectedPeriod;

  Set<PeriodType> get availableIntervals => state.intervals;

  @override
  TimeIntervalsSessionState build(
    PeriodType initialPeriod,
    bool allowIntervalCustomization,
  ) {
    final intervals = allowIntervalCustomization
        ? PeriodType.sanitizeIntervals(PeriodType.customizableIntervals)
        : PeriodType.sanitizeIntervals(PeriodType.defaultChartIntervals);

    final validPeriod = PeriodType.resolveSelectedPeriod(
      initialPeriod,
      intervals,
    );
    return TimeIntervalsSessionState(
      selectedPeriod: validPeriod,
      intervals: intervals.toSet(),
    );
  }

  void setPeriod(PeriodType period) {
    final newPeriod = PeriodType.resolveSelectedPeriod(
      period,
      state.intervals.toList(),
    );
    state = state.copyWith(selectedPeriod: newPeriod);
  }

  bool addPeriod(PeriodType newPeriod) {
    if (state.intervals.add(newPeriod)) {
      state = state.copyWith(intervals: state.intervals);
      return true;
    }
    return false;
  }

  bool removePeriod(PeriodType period) {
    if (state.intervals.remove(period)) {
      state = state.copyWith(intervals: state.intervals);
      return true;
    }
    return false;
  }

  void setCustomIntervals(List<PeriodType> newIntervals) {
    final sanitized = PeriodType.sanitizeIntervals(newIntervals);
    final nextPeriod = PeriodType.resolveSelectedPeriod(
      state.selectedPeriod,
      sanitized,
    );
    state = TimeIntervalsSessionState(
      selectedPeriod: nextPeriod,
      intervals: sanitized.toSet(),
    );
  }
}
