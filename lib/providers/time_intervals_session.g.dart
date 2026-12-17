// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_intervals_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TimeIntervalsSession)
final timeIntervalsSessionProvider = TimeIntervalsSessionFamily._();

final class TimeIntervalsSessionProvider
    extends $NotifierProvider<TimeIntervalsSession, TimeIntervalsSessionState> {
  TimeIntervalsSessionProvider._({
    required TimeIntervalsSessionFamily super.from,
    required (PeriodType, bool) super.argument,
  }) : super(
         retry: null,
         name: r'timeIntervalsSessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$timeIntervalsSessionHash();

  @override
  String toString() {
    return r'timeIntervalsSessionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TimeIntervalsSession create() => TimeIntervalsSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimeIntervalsSessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimeIntervalsSessionState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TimeIntervalsSessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$timeIntervalsSessionHash() =>
    r'7b7b5974c9dcf017bd235d7aea49dde8ce622c4e';

final class TimeIntervalsSessionFamily extends $Family
    with
        $ClassFamilyOverride<
          TimeIntervalsSession,
          TimeIntervalsSessionState,
          TimeIntervalsSessionState,
          TimeIntervalsSessionState,
          (PeriodType, bool)
        > {
  TimeIntervalsSessionFamily._()
    : super(
        retry: null,
        name: r'timeIntervalsSessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TimeIntervalsSessionProvider call(
    PeriodType initialPeriod,
    bool allowIntervalCustomization,
  ) => TimeIntervalsSessionProvider._(
    argument: (initialPeriod, allowIntervalCustomization),
    from: this,
  );

  @override
  String toString() => r'timeIntervalsSessionProvider';
}

abstract class _$TimeIntervalsSession
    extends $Notifier<TimeIntervalsSessionState> {
  late final _$args = ref.$arg as (PeriodType, bool);
  PeriodType get initialPeriod => _$args.$1;
  bool get allowIntervalCustomization => _$args.$2;

  TimeIntervalsSessionState build(
    PeriodType initialPeriod,
    bool allowIntervalCustomization,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<TimeIntervalsSessionState, TimeIntervalsSessionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TimeIntervalsSessionState, TimeIntervalsSessionState>,
              TimeIntervalsSessionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
