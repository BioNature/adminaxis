// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/change_request.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class ChangeRequestState extends $pb.ProtobufEnum {
  static const ChangeRequestState CHANGE_REQUEST_STATE_UNSPECIFIED =
      ChangeRequestState._(
          0, _omitEnumNames ? '' : 'CHANGE_REQUEST_STATE_UNSPECIFIED');
  static const ChangeRequestState CHANGE_REQUEST_STATE_PENDING =
      ChangeRequestState._(
          1, _omitEnumNames ? '' : 'CHANGE_REQUEST_STATE_PENDING');
  static const ChangeRequestState CHANGE_REQUEST_STATE_APPROVED =
      ChangeRequestState._(
          2, _omitEnumNames ? '' : 'CHANGE_REQUEST_STATE_APPROVED');
  static const ChangeRequestState CHANGE_REQUEST_STATE_REJECTED =
      ChangeRequestState._(
          3, _omitEnumNames ? '' : 'CHANGE_REQUEST_STATE_REJECTED');
  static const ChangeRequestState CHANGE_REQUEST_STATE_CANCELLED =
      ChangeRequestState._(
          4, _omitEnumNames ? '' : 'CHANGE_REQUEST_STATE_CANCELLED');

  static const $core.List<ChangeRequestState> values = <ChangeRequestState>[
    CHANGE_REQUEST_STATE_UNSPECIFIED,
    CHANGE_REQUEST_STATE_PENDING,
    CHANGE_REQUEST_STATE_APPROVED,
    CHANGE_REQUEST_STATE_REJECTED,
    CHANGE_REQUEST_STATE_CANCELLED,
  ];

  static final $core.List<ChangeRequestState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static ChangeRequestState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ChangeRequestState._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
