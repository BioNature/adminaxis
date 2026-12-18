// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/role.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

/// RoleGroupState tells whether a role has its directory group.
class RoleGroupState extends $pb.ProtobufEnum {
  /// Not applicable (SuperAdmin is not a group).
  static const RoleGroupState ROLE_GROUP_STATE_UNSPECIFIED =
      RoleGroupState._(0, _omitEnumNames ? '' : 'ROLE_GROUP_STATE_UNSPECIFIED');

  /// Mode 1: AdminAxis creates the group with the role's first member.
  static const RoleGroupState ROLE_GROUP_STATE_MANAGED =
      RoleGroupState._(1, _omitEnumNames ? '' : 'ROLE_GROUP_STATE_MANAGED');

  /// External directory: the group exists in the start branch.
  static const RoleGroupState ROLE_GROUP_STATE_EXISTS =
      RoleGroupState._(2, _omitEnumNames ? '' : 'ROLE_GROUP_STATE_EXISTS');

  /// External directory: no such group in the start branch – the role gives
  /// nothing until the directory's administrator creates it.
  static const RoleGroupState ROLE_GROUP_STATE_MISSING =
      RoleGroupState._(3, _omitEnumNames ? '' : 'ROLE_GROUP_STATE_MISSING');

  /// External directory not reachable right now.
  static const RoleGroupState ROLE_GROUP_STATE_UNKNOWN =
      RoleGroupState._(4, _omitEnumNames ? '' : 'ROLE_GROUP_STATE_UNKNOWN');

  static const $core.List<RoleGroupState> values = <RoleGroupState>[
    ROLE_GROUP_STATE_UNSPECIFIED,
    ROLE_GROUP_STATE_MANAGED,
    ROLE_GROUP_STATE_EXISTS,
    ROLE_GROUP_STATE_MISSING,
    ROLE_GROUP_STATE_UNKNOWN,
  ];

  static final $core.List<RoleGroupState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static RoleGroupState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RoleGroupState._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
