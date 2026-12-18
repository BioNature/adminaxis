// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/user.proto.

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

import 'package:protobuf/well_known_types/google/protobuf/timestamp.pbjson.dart'
    as $0;

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'create_time',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createTime'
    },
    {'1': 'roles', '3': 5, '4': 3, '5': 9, '10': 'roles'},
    {'1': 'account_zero', '3': 6, '4': 1, '5': 8, '10': 'accountZero'},
    {
      '1': 'undefined_role_groups',
      '3': 7,
      '4': 3,
      '5': 9,
      '10': 'undefinedRoleGroups'
    },
    {'1': 'disabled', '3': 8, '4': 1, '5': 8, '10': 'disabled'},
    {'1': 'permissions', '3': 9, '4': 3, '5': 9, '10': 'permissions'},
    {'1': 'directory_id', '3': 10, '4': 1, '5': 9, '10': 'directoryId'},
    {'1': 'given_name', '3': 11, '4': 1, '5': 9, '10': 'givenName'},
    {'1': 'surname', '3': 12, '4': 1, '5': 9, '10': 'surname'},
    {'1': 'mobile', '3': 13, '4': 1, '5': 9, '10': 'mobile'},
    {'1': 'title', '3': 14, '4': 1, '5': 9, '10': 'title'},
    {'1': 'department', '3': 15, '4': 1, '5': 9, '10': 'department'},
    {'1': 'company', '3': 16, '4': 1, '5': 9, '10': 'company'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZRIhCgxkaXNwbGF5X25hbWUYAiABKA'
    'lSC2Rpc3BsYXlOYW1lEhQKBWVtYWlsGAMgASgJUgVlbWFpbBI7CgtjcmVhdGVfdGltZRgEIAEo'
    'CzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCmNyZWF0ZVRpbWUSFAoFcm9sZXMYBSADKA'
    'lSBXJvbGVzEiEKDGFjY291bnRfemVybxgGIAEoCFILYWNjb3VudFplcm8SMgoVdW5kZWZpbmVk'
    'X3JvbGVfZ3JvdXBzGAcgAygJUhN1bmRlZmluZWRSb2xlR3JvdXBzEhoKCGRpc2FibGVkGAggAS'
    'gIUghkaXNhYmxlZBIgCgtwZXJtaXNzaW9ucxgJIAMoCVILcGVybWlzc2lvbnMSIQoMZGlyZWN0'
    'b3J5X2lkGAogASgJUgtkaXJlY3RvcnlJZBIdCgpnaXZlbl9uYW1lGAsgASgJUglnaXZlbk5hbW'
    'USGAoHc3VybmFtZRgMIAEoCVIHc3VybmFtZRIWCgZtb2JpbGUYDSABKAlSBm1vYmlsZRIUCgV0'
    'aXRsZRgOIAEoCVIFdGl0bGUSHgoKZGVwYXJ0bWVudBgPIAEoCVIKZGVwYXJ0bWVudBIYCgdjb2'
    '1wYW55GBAgASgJUgdjb21wYW55');

@$core.Deprecated('Use listUsersRequestDescriptor instead')
const ListUsersRequest$json = {
  '1': 'ListUsersRequest',
};

/// Descriptor for `ListUsersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUsersRequestDescriptor =
    $convert.base64Decode('ChBMaXN0VXNlcnNSZXF1ZXN0');

@$core.Deprecated('Use listUsersResponseDescriptor instead')
const ListUsersResponse$json = {
  '1': 'ListUsersResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'users'
    },
    {
      '1': 'directory_unavailable',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'directoryUnavailable'
    },
  ],
};

/// Descriptor for `ListUsersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUsersResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0VXNlcnNSZXNwb25zZRIoCgV1c2VycxgBIAMoCzISLmFkbWluYXhpcy52MS5Vc2VyUg'
    'V1c2VycxIzChVkaXJlY3RvcnlfdW5hdmFpbGFibGUYAiABKAhSFGRpcmVjdG9yeVVuYXZhaWxh'
    'Ymxl');

@$core.Deprecated('Use getUserRequestDescriptor instead')
const GetUserRequest$json = {
  '1': 'GetUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `GetUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserRequestDescriptor = $convert.base64Decode(
    'Cg5HZXRVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use getUserResponseDescriptor instead')
const GetUserResponse$json = {
  '1': 'GetUserResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `GetUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRVc2VyUmVzcG9uc2USJgoEdXNlchgBIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUgR1c2'
    'Vy');

@$core.Deprecated('Use createUserRequestDescriptor instead')
const CreateUserRequest$json = {
  '1': 'CreateUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 4, '4': 1, '5': 9, '10': 'password'},
    {'1': 'roles', '3': 5, '4': 3, '5': 9, '10': 'roles'},
    {'1': 'given_name', '3': 6, '4': 1, '5': 9, '10': 'givenName'},
    {'1': 'surname', '3': 7, '4': 1, '5': 9, '10': 'surname'},
    {'1': 'mobile', '3': 8, '4': 1, '5': 9, '10': 'mobile'},
    {'1': 'title', '3': 9, '4': 1, '5': 9, '10': 'title'},
    {'1': 'department', '3': 10, '4': 1, '5': 9, '10': 'department'},
    {'1': 'company', '3': 11, '4': 1, '5': 9, '10': 'company'},
  ],
};

/// Descriptor for `CreateUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createUserRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSIQoMZGlzcG'
    'xheV9uYW1lGAIgASgJUgtkaXNwbGF5TmFtZRIUCgVlbWFpbBgDIAEoCVIFZW1haWwSGgoIcGFz'
    'c3dvcmQYBCABKAlSCHBhc3N3b3JkEhQKBXJvbGVzGAUgAygJUgVyb2xlcxIdCgpnaXZlbl9uYW'
    '1lGAYgASgJUglnaXZlbk5hbWUSGAoHc3VybmFtZRgHIAEoCVIHc3VybmFtZRIWCgZtb2JpbGUY'
    'CCABKAlSBm1vYmlsZRIUCgV0aXRsZRgJIAEoCVIFdGl0bGUSHgoKZGVwYXJ0bWVudBgKIAEoCV'
    'IKZGVwYXJ0bWVudBIYCgdjb21wYW55GAsgASgJUgdjb21wYW55');

@$core.Deprecated('Use createUserResponseDescriptor instead')
const CreateUserResponse$json = {
  '1': 'CreateUserResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `CreateUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createUserResponseDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVVc2VyUmVzcG9uc2USJgoEdXNlchgBIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUg'
    'R1c2Vy');

@$core.Deprecated('Use updateUserRolesRequestDescriptor instead')
const UpdateUserRolesRequest$json = {
  '1': 'UpdateUserRolesRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'roles', '3': 2, '4': 3, '5': 9, '10': 'roles'},
  ],
};

/// Descriptor for `UpdateUserRolesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserRolesRequestDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVVc2VyUm9sZXNSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZRIUCg'
        'Vyb2xlcxgCIAMoCVIFcm9sZXM=');

@$core.Deprecated('Use updateUserRolesResponseDescriptor instead')
const UpdateUserRolesResponse$json = {
  '1': 'UpdateUserRolesResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `UpdateUserRolesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserRolesResponseDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVVc2VyUm9sZXNSZXNwb25zZRImCgR1c2VyGAEgASgLMhIuYWRtaW5heGlzLnYxLl'
        'VzZXJSBHVzZXI=');

const $core.Map<$core.String, $core.dynamic> UserServiceBase$json = {
  '1': 'UserService',
  '2': [
    {
      '1': 'ListUsers',
      '2': '.adminaxis.v1.ListUsersRequest',
      '3': '.adminaxis.v1.ListUsersResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetUser',
      '2': '.adminaxis.v1.GetUserRequest',
      '3': '.adminaxis.v1.GetUserResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CreateUser',
      '2': '.adminaxis.v1.CreateUserRequest',
      '3': '.adminaxis.v1.CreateUserResponse'
    },
    {
      '1': 'UpdateUserRoles',
      '2': '.adminaxis.v1.UpdateUserRolesRequest',
      '3': '.adminaxis.v1.UpdateUserRolesResponse'
    },
  ],
};

@$core.Deprecated('Use userServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    UserServiceBase$messageJson = {
  '.adminaxis.v1.ListUsersRequest': ListUsersRequest$json,
  '.adminaxis.v1.ListUsersResponse': ListUsersResponse$json,
  '.adminaxis.v1.User': User$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.GetUserRequest': GetUserRequest$json,
  '.adminaxis.v1.GetUserResponse': GetUserResponse$json,
  '.adminaxis.v1.CreateUserRequest': CreateUserRequest$json,
  '.adminaxis.v1.CreateUserResponse': CreateUserResponse$json,
  '.adminaxis.v1.UpdateUserRolesRequest': UpdateUserRolesRequest$json,
  '.adminaxis.v1.UpdateUserRolesResponse': UpdateUserRolesResponse$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJRCglMaXN0VXNlcnMSHi5hZG1pbmF4aXMudjEuTGlzdFVzZXJzUmVxdW'
    'VzdBofLmFkbWluYXhpcy52MS5MaXN0VXNlcnNSZXNwb25zZSIDkAIBEksKB0dldFVzZXISHC5h'
    'ZG1pbmF4aXMudjEuR2V0VXNlclJlcXVlc3QaHS5hZG1pbmF4aXMudjEuR2V0VXNlclJlc3Bvbn'
    'NlIgOQAgESTwoKQ3JlYXRlVXNlchIfLmFkbWluYXhpcy52MS5DcmVhdGVVc2VyUmVxdWVzdBog'
    'LmFkbWluYXhpcy52MS5DcmVhdGVVc2VyUmVzcG9uc2USXgoPVXBkYXRlVXNlclJvbGVzEiQuYW'
    'RtaW5heGlzLnYxLlVwZGF0ZVVzZXJSb2xlc1JlcXVlc3QaJS5hZG1pbmF4aXMudjEuVXBkYXRl'
    'VXNlclJvbGVzUmVzcG9uc2U=');
