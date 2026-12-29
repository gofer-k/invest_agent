// This is a generated file - do not edit.
//
// Generated from signals.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

import 'signals.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'signals.pbenum.dart';

class IndicatorSignal extends $pb.GeneratedMessage {
  factory IndicatorSignal({
    SignalType? type,
    $core.String? color,
  }) {
    final result = IndicatorSignal._();
    if (type != null) result.type = type;
    if (color != null) result.color = color;
    return result;
  }

  IndicatorSignal._();

  factory IndicatorSignal.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignal()..mergeFromBuffer(data, registry);
  factory IndicatorSignal.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignal()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IndicatorSignal',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'trading.signals'),
      createEmptyInstance: IndicatorSignal.$_createMessage)
    ..aE<SignalType>(1, _omitFieldNames ? '' : 'type',
        enumValues: SignalType.values)
    ..aOS(2, _omitFieldNames ? '' : 'color')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignal clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignal copyWith(void Function(IndicatorSignal) updates) =>
      super.copyWith((message) => updates(message as IndicatorSignal))
          as IndicatorSignal;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IndicatorSignal() / IndicatorSignal.new instead')
  static IndicatorSignal create() => IndicatorSignal._();
  static $pb.GeneratedMessage $_createMessage() => IndicatorSignal._();
  @$core.override
  IndicatorSignal createEmptyInstance() => IndicatorSignal._();
  @$core.pragma('dart2js:noInline')
  static IndicatorSignal getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IndicatorSignal>(
          IndicatorSignal.$_createMessage);
  static IndicatorSignal? _defaultInstance;

  @$pb.TagNumber(1)
  SignalType get type => $_getN(0);
  @$pb.TagNumber(1)
  set type(SignalType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get color => $_getSZ(1);
  @$pb.TagNumber(2)
  set color($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasColor() => $_has(1);
  @$pb.TagNumber(2)
  void clearColor() => $_clearField(2);
}

class IndicatorSignalPoint extends $pb.GeneratedMessage {
  factory IndicatorSignalPoint({
    $0.Timestamp? timestamp,
    IndicatorSignal? config,
    $core.double? value,
  }) {
    final result = IndicatorSignalPoint._();
    if (timestamp != null) result.timestamp = timestamp;
    if (config != null) result.config = config;
    if (value != null) result.value = value;
    return result;
  }

  IndicatorSignalPoint._();

  factory IndicatorSignalPoint.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignalPoint()..mergeFromBuffer(data, registry);
  factory IndicatorSignalPoint.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignalPoint()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IndicatorSignalPoint',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'trading.signals'),
      createEmptyInstance: IndicatorSignalPoint.$_createMessage)
    ..aOM<$0.Timestamp>(1, _omitFieldNames ? '' : 'timestamp',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<IndicatorSignal>(2, _omitFieldNames ? '' : 'config',
        subBuilder: IndicatorSignal.$_createMessage)
    ..aD(3, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignalPoint clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignalPoint copyWith(void Function(IndicatorSignalPoint) updates) =>
      super.copyWith((message) => updates(message as IndicatorSignalPoint))
          as IndicatorSignalPoint;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use IndicatorSignalPoint() / IndicatorSignalPoint.new instead')
  static IndicatorSignalPoint create() => IndicatorSignalPoint._();
  static $pb.GeneratedMessage $_createMessage() => IndicatorSignalPoint._();
  @$core.override
  IndicatorSignalPoint createEmptyInstance() => IndicatorSignalPoint._();
  @$core.pragma('dart2js:noInline')
  static IndicatorSignalPoint getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IndicatorSignalPoint>(
          IndicatorSignalPoint.$_createMessage);
  static IndicatorSignalPoint? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Timestamp get timestamp => $_getN(0);
  @$pb.TagNumber(1)
  set timestamp($0.Timestamp value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Timestamp ensureTimestamp() => $_ensure(0);

  @$pb.TagNumber(2)
  IndicatorSignal get config => $_getN(1);
  @$pb.TagNumber(2)
  set config(IndicatorSignal value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasConfig() => $_has(1);
  @$pb.TagNumber(2)
  void clearConfig() => $_clearField(2);
  @$pb.TagNumber(2)
  IndicatorSignal ensureConfig() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.double get value => $_getN(2);
  @$pb.TagNumber(3)
  set value($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearValue() => $_clearField(3);
}

class IndicatorSignalSeries extends $pb.GeneratedMessage {
  factory IndicatorSignalSeries({
    $core.Iterable<IndicatorSignalPoint>? point,
  }) {
    final result = IndicatorSignalSeries._();
    if (point != null) result.point.addAll(point);
    return result;
  }

  IndicatorSignalSeries._();

  factory IndicatorSignalSeries.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignalSeries()..mergeFromBuffer(data, registry);
  factory IndicatorSignalSeries.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IndicatorSignalSeries()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IndicatorSignalSeries',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'trading.signals'),
      createEmptyInstance: IndicatorSignalSeries.$_createMessage)
    ..pPM<IndicatorSignalPoint>(1, _omitFieldNames ? '' : 'point',
        subBuilder: IndicatorSignalPoint.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignalSeries clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IndicatorSignalSeries copyWith(
          void Function(IndicatorSignalSeries) updates) =>
      super.copyWith((message) => updates(message as IndicatorSignalSeries))
          as IndicatorSignalSeries;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use IndicatorSignalSeries() / IndicatorSignalSeries.new instead')
  static IndicatorSignalSeries create() => IndicatorSignalSeries._();
  static $pb.GeneratedMessage $_createMessage() => IndicatorSignalSeries._();
  @$core.override
  IndicatorSignalSeries createEmptyInstance() => IndicatorSignalSeries._();
  @$core.pragma('dart2js:noInline')
  static IndicatorSignalSeries getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IndicatorSignalSeries>(
          IndicatorSignalSeries.$_createMessage);
  static IndicatorSignalSeries? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<IndicatorSignalPoint> get point => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
