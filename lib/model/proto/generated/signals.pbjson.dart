// This is a generated file - do not edit.
//
// Generated from signals.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use signalTypeDescriptor instead')
const SignalType$json = {
  '1': 'SignalType',
  '2': [
    {'1': 'UNDEFINED', '2': 0},
    {'1': 'DEATHCROSS', '2': 1},
    {'1': 'GOLDENCROSS', '2': 2},
  ],
};

/// Descriptor for `SignalType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List signalTypeDescriptor = $convert.base64Decode(
    'CgpTaWduYWxUeXBlEg0KCVVOREVGSU5FRBAAEg4KCkRFQVRIQ1JPU1MQARIPCgtHT0xERU5DUk'
    '9TUxAC');

@$core.Deprecated('Use indicatorSignalDescriptor instead')
const IndicatorSignal$json = {
  '1': 'IndicatorSignal',
  '2': [
    {
      '1': 'type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.trading.signals.SignalType',
      '10': 'type'
    },
    {'1': 'color', '3': 2, '4': 1, '5': 9, '10': 'color'},
  ],
};

/// Descriptor for `IndicatorSignal`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List indicatorSignalDescriptor = $convert.base64Decode(
    'Cg9JbmRpY2F0b3JTaWduYWwSLwoEdHlwZRgBIAEoDjIbLnRyYWRpbmcuc2lnbmFscy5TaWduYW'
    'xUeXBlUgR0eXBlEhQKBWNvbG9yGAIgASgJUgVjb2xvcg==');

@$core.Deprecated('Use indicatorSignalPointDescriptor instead')
const IndicatorSignalPoint$json = {
  '1': 'IndicatorSignalPoint',
  '2': [
    {
      '1': 'timestamp',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
    {
      '1': 'config',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.trading.signals.IndicatorSignal',
      '10': 'config'
    },
    {'1': 'value', '3': 3, '4': 1, '5': 1, '10': 'value'},
  ],
};

/// Descriptor for `IndicatorSignalPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List indicatorSignalPointDescriptor = $convert.base64Decode(
    'ChRJbmRpY2F0b3JTaWduYWxQb2ludBI4Cgl0aW1lc3RhbXAYASABKAsyGi5nb29nbGUucHJvdG'
    '9idWYuVGltZXN0YW1wUgl0aW1lc3RhbXASOAoGY29uZmlnGAIgASgLMiAudHJhZGluZy5zaWdu'
    'YWxzLkluZGljYXRvclNpZ25hbFIGY29uZmlnEhQKBXZhbHVlGAMgASgBUgV2YWx1ZQ==');

@$core.Deprecated('Use indicatorSignalSeriesDescriptor instead')
const IndicatorSignalSeries$json = {
  '1': 'IndicatorSignalSeries',
  '2': [
    {
      '1': 'point',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.trading.signals.IndicatorSignalPoint',
      '10': 'point'
    },
  ],
};

/// Descriptor for `IndicatorSignalSeries`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List indicatorSignalSeriesDescriptor = $convert.base64Decode(
    'ChVJbmRpY2F0b3JTaWduYWxTZXJpZXMSOwoFcG9pbnQYASADKAsyJS50cmFkaW5nLnNpZ25hbH'
    'MuSW5kaWNhdG9yU2lnbmFsUG9pbnRSBXBvaW50');
