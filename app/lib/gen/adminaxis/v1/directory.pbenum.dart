// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/directory.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

/// DirectoryMode is the source of user accounts. Account 0 always lives in
/// the internal directory, whatever the mode.
class DirectoryMode extends $pb.ProtobufEnum {
  /// Not configured yet.
  static const DirectoryMode DIRECTORY_MODE_UNSPECIFIED =
      DirectoryMode._(0, _omitEnumNames ? '' : 'DIRECTORY_MODE_UNSPECIFIED');

  /// Mode 1: all accounts in the internal OpenLDAP (starting from scratch).
  static const DirectoryMode DIRECTORY_MODE_INTERNAL =
      DirectoryMode._(1, _omitEnumNames ? '' : 'DIRECTORY_MODE_INTERNAL');

  /// Mode 2: people from an existing Active Directory (LDAPS).
  static const DirectoryMode DIRECTORY_MODE_ACTIVE_DIRECTORY = DirectoryMode._(
      2, _omitEnumNames ? '' : 'DIRECTORY_MODE_ACTIVE_DIRECTORY');

  /// Mode 3: people from an existing external OpenLDAP (LDAPS).
  static const DirectoryMode DIRECTORY_MODE_EXTERNAL_LDAP =
      DirectoryMode._(3, _omitEnumNames ? '' : 'DIRECTORY_MODE_EXTERNAL_LDAP');

  static const $core.List<DirectoryMode> values = <DirectoryMode>[
    DIRECTORY_MODE_UNSPECIFIED,
    DIRECTORY_MODE_INTERNAL,
    DIRECTORY_MODE_ACTIVE_DIRECTORY,
    DIRECTORY_MODE_EXTERNAL_LDAP,
  ];

  static final $core.List<DirectoryMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static DirectoryMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DirectoryMode._(super.value, super.name);
}

/// LoginOrder is which part of the name comes first in a login.
class LoginOrder extends $pb.ProtobufEnum {
  static const LoginOrder LOGIN_ORDER_UNSPECIFIED =
      LoginOrder._(0, _omitEnumNames ? '' : 'LOGIN_ORDER_UNSPECIFIED');

  /// jan.kowalski
  static const LoginOrder LOGIN_ORDER_GIVEN_NAME_FIRST =
      LoginOrder._(1, _omitEnumNames ? '' : 'LOGIN_ORDER_GIVEN_NAME_FIRST');

  /// kowalski.jan
  static const LoginOrder LOGIN_ORDER_SURNAME_FIRST =
      LoginOrder._(2, _omitEnumNames ? '' : 'LOGIN_ORDER_SURNAME_FIRST');

  static const $core.List<LoginOrder> values = <LoginOrder>[
    LOGIN_ORDER_UNSPECIFIED,
    LOGIN_ORDER_GIVEN_NAME_FIRST,
    LOGIN_ORDER_SURNAME_FIRST,
  ];

  static final $core.List<LoginOrder?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static LoginOrder? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const LoginOrder._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
