// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'multi_chart_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MultiChartNotifier)
final multiChartProvider = MultiChartNotifierFamily._();

final class MultiChartNotifierProvider
    extends
        $AsyncNotifierProvider<MultiChartNotifier, MultiChartNotifierState> {
  MultiChartNotifierProvider._({
    required MultiChartNotifierFamily super.from,
    required (CacheKeyType?, bool?) super.argument,
  }) : super(
         retry: null,
         name: r'multiChartProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$multiChartNotifierHash();

  @override
  String toString() {
    return r'multiChartProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  MultiChartNotifier create() => MultiChartNotifier();

  @override
  bool operator ==(Object other) {
    return other is MultiChartNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$multiChartNotifierHash() =>
    r'aa460f4c9eaf752969890ac74d620303cb7edde6';

final class MultiChartNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          MultiChartNotifier,
          AsyncValue<MultiChartNotifierState>,
          MultiChartNotifierState,
          FutureOr<MultiChartNotifierState>,
          (CacheKeyType?, bool?)
        > {
  MultiChartNotifierFamily._()
    : super(
        retry: null,
        name: r'multiChartProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MultiChartNotifierProvider call([CacheKeyType? type, bool? keepAlive]) =>
      MultiChartNotifierProvider._(argument: (type, keepAlive), from: this);

  @override
  String toString() => r'multiChartProvider';
}

abstract class _$MultiChartNotifier
    extends $AsyncNotifier<MultiChartNotifierState> {
  late final _$args = ref.$arg as (CacheKeyType?, bool?);
  CacheKeyType? get type => _$args.$1;
  bool? get keepAlive => _$args.$2;

  FutureOr<MultiChartNotifierState> build([
    CacheKeyType? type,
    bool? keepAlive,
  ]);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<MultiChartNotifierState>,
              MultiChartNotifierState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<MultiChartNotifierState>,
                MultiChartNotifierState
              >,
              AsyncValue<MultiChartNotifierState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}

@ProviderFor(sortedMultiCharts)
final sortedMultiChartsProvider = SortedMultiChartsFamily._();

final class SortedMultiChartsProvider
    extends
        $FunctionalProvider<
          List<MultiChartConfig>,
          List<MultiChartConfig>,
          List<MultiChartConfig>
        >
    with $Provider<List<MultiChartConfig>> {
  SortedMultiChartsProvider._({
    required SortedMultiChartsFamily super.from,
    required CacheKeyType? super.argument,
  }) : super(
         retry: null,
         name: r'sortedMultiChartsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sortedMultiChartsHash();

  @override
  String toString() {
    return r'sortedMultiChartsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<MultiChartConfig>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<MultiChartConfig> create(Ref ref) {
    final argument = this.argument as CacheKeyType?;
    return sortedMultiCharts(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<MultiChartConfig> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<MultiChartConfig>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SortedMultiChartsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sortedMultiChartsHash() => r'3bf7a452b8dcc1fea71e506a0bf9f32247ce0a01';

final class SortedMultiChartsFamily extends $Family
    with $FunctionalFamilyOverride<List<MultiChartConfig>, CacheKeyType?> {
  SortedMultiChartsFamily._()
    : super(
        retry: null,
        name: r'sortedMultiChartsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SortedMultiChartsProvider call(CacheKeyType? type) =>
      SortedMultiChartsProvider._(argument: type, from: this);

  @override
  String toString() => r'sortedMultiChartsProvider';
}

@ProviderFor(removeMultiChartBy)
final removeMultiChartByProvider = RemoveMultiChartByFamily._();

final class RemoveMultiChartByProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  RemoveMultiChartByProvider._({
    required RemoveMultiChartByFamily super.from,
    required (CacheKeyType?, AssetConfig) super.argument,
  }) : super(
         retry: null,
         name: r'removeMultiChartByProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$removeMultiChartByHash();

  @override
  String toString() {
    return r'removeMultiChartByProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as (CacheKeyType?, AssetConfig);
    return removeMultiChartBy(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RemoveMultiChartByProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$removeMultiChartByHash() =>
    r'50f36c70c790275ad91761a7291d045791227706';

final class RemoveMultiChartByFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<void>,
          (CacheKeyType?, AssetConfig)
        > {
  RemoveMultiChartByFamily._()
    : super(
        retry: null,
        name: r'removeMultiChartByProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RemoveMultiChartByProvider call(CacheKeyType? type, AssetConfig asset) =>
      RemoveMultiChartByProvider._(argument: (type, asset), from: this);

  @override
  String toString() => r'removeMultiChartByProvider';
}
