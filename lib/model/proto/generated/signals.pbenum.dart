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

class SignalType extends $pb.ProtobufEnum {
  static const SignalType UNDEFINED =
      SignalType._(0, _omitEnumNames ? '' : 'UNDEFINED');
  static const SignalType DEATHCROSS =
      SignalType._(1, _omitEnumNames ? '' : 'DEATHCROSS');
  static const SignalType GOLDENCROSS =
      SignalType._(2, _omitEnumNames ? '' : 'GOLDENCROSS');

  static const $core.List<SignalType> values = <SignalType>[
    UNDEFINED,
    DEATHCROSS,
    GOLDENCROSS,
  ];

  static final $core.List<SignalType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static SignalType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SignalType._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
