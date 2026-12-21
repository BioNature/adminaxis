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

import 'package:protobuf/well_known_types/google/protobuf/field_mask.pbjson.dart'
    as $1;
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
    {
      '1': 'password_must_change',
      '3': 17,
      '4': 1,
      '5': 8,
      '10': 'passwordMustChange'
    },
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
    '1wYW55GBAgASgJUgdjb21wYW55EjAKFHBhc3N3b3JkX211c3RfY2hhbmdlGBEgASgIUhJwYXNz'
    'd29yZE11c3RDaGFuZ2U=');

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
    {'1': 'container', '3': 12, '4': 1, '5': 9, '10': 'container'},
    {'1': 'no_role', '3': 13, '4': 1, '5': 8, '10': 'noRole'},
  ],
};

/// Descriptor for `CreateUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createUserRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSIQoMZGlzcG'
    'xheV9uYW1lGAIgASgJUgtkaXNwbGF5TmFtZRIUCgVlbWFpbBgDIAEoCVIFZW1haWwSGgoIcGFz'
    'c3dvcmQYBCABKAlSCHBhc3N3b3JkEhQKBXJvbGVzGAUgAygJUgVyb2xlcxIdCgpnaXZlbl9uYW'
    '1lGAYgASgJUglnaXZlbk5hbWUSGAoHc3VybmFtZRgHIAEoCVIHc3VybmFtZRIWCgZtb2JpbGUY'
    'CCABKAlSBm1vYmlsZRIUCgV0aXRsZRgJIAEoCVIFdGl0bGUSHgoKZGVwYXJ0bWVudBgKIAEoCV'
    'IKZGVwYXJ0bWVudBIYCgdjb21wYW55GAsgASgJUgdjb21wYW55EhwKCWNvbnRhaW5lchgMIAEo'
    'CVIJY29udGFpbmVyEhcKB25vX3JvbGUYDSABKAhSBm5vUm9sZQ==');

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

@$core.Deprecated('Use updateUserRequestDescriptor instead')
const UpdateUserRequest$json = {
  '1': 'UpdateUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {
      '1': 'user',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
    {
      '1': 'update_mask',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.FieldMask',
      '10': 'updateMask'
    },
  ],
};

/// Descriptor for `UpdateUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserRequestDescriptor = $convert.base64Decode(
    'ChFVcGRhdGVVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSJgoEdXNlch'
    'gCIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUgR1c2VyEjsKC3VwZGF0ZV9tYXNrGAMgASgLMhou'
    'Z29vZ2xlLnByb3RvYnVmLkZpZWxkTWFza1IKdXBkYXRlTWFzaw==');

@$core.Deprecated('Use updateUserResponseDescriptor instead')
const UpdateUserResponse$json = {
  '1': 'UpdateUserResponse',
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

/// Descriptor for `UpdateUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateUserResponseDescriptor = $convert.base64Decode(
    'ChJVcGRhdGVVc2VyUmVzcG9uc2USJgoEdXNlchgBIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUg'
    'R1c2Vy');

@$core.Deprecated('Use resetUserPasswordRequestDescriptor instead')
const ResetUserPasswordRequest$json = {
  '1': 'ResetUserPasswordRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'permanent', '3': 3, '4': 1, '5': 8, '10': 'permanent'},
  ],
};

/// Descriptor for `ResetUserPasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resetUserPasswordRequestDescriptor = $convert.base64Decode(
    'ChhSZXNldFVzZXJQYXNzd29yZFJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEh'
    'oKCHBhc3N3b3JkGAIgASgJUghwYXNzd29yZBIcCglwZXJtYW5lbnQYAyABKAhSCXBlcm1hbmVu'
    'dA==');

@$core.Deprecated('Use resetUserPasswordResponseDescriptor instead')
const ResetUserPasswordResponse$json = {
  '1': 'ResetUserPasswordResponse',
};

/// Descriptor for `ResetUserPasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resetUserPasswordResponseDescriptor =
    $convert.base64Decode('ChlSZXNldFVzZXJQYXNzd29yZFJlc3BvbnNl');

@$core.Deprecated('Use disableUserRequestDescriptor instead')
const DisableUserRequest$json = {
  '1': 'DisableUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `DisableUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disableUserRequestDescriptor =
    $convert.base64Decode(
        'ChJEaXNhYmxlVXNlclJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use disableUserResponseDescriptor instead')
const DisableUserResponse$json = {
  '1': 'DisableUserResponse',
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

/// Descriptor for `DisableUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disableUserResponseDescriptor = $convert.base64Decode(
    'ChNEaXNhYmxlVXNlclJlc3BvbnNlEiYKBHVzZXIYASABKAsyEi5hZG1pbmF4aXMudjEuVXNlcl'
    'IEdXNlcg==');

@$core.Deprecated('Use enableUserRequestDescriptor instead')
const EnableUserRequest$json = {
  '1': 'EnableUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `EnableUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List enableUserRequestDescriptor = $convert.base64Decode(
    'ChFFbmFibGVVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use enableUserResponseDescriptor instead')
const EnableUserResponse$json = {
  '1': 'EnableUserResponse',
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

/// Descriptor for `EnableUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List enableUserResponseDescriptor = $convert.base64Decode(
    'ChJFbmFibGVVc2VyUmVzcG9uc2USJgoEdXNlchgBIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUg'
    'R1c2Vy');

@$core.Deprecated('Use deleteUserRequestDescriptor instead')
const DeleteUserRequest$json = {
  '1': 'DeleteUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `DeleteUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteUserRequestDescriptor = $convert.base64Decode(
    'ChFEZWxldGVVc2VyUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use deleteUserResponseDescriptor instead')
const DeleteUserResponse$json = {
  '1': 'DeleteUserResponse',
};

/// Descriptor for `DeleteUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteUserResponseDescriptor =
    $convert.base64Decode('ChJEZWxldGVVc2VyUmVzcG9uc2U=');

@$core.Deprecated('Use getPasswordPolicyRequestDescriptor instead')
const GetPasswordPolicyRequest$json = {
  '1': 'GetPasswordPolicyRequest',
};

/// Descriptor for `GetPasswordPolicyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordPolicyRequestDescriptor =
    $convert.base64Decode('ChhHZXRQYXNzd29yZFBvbGljeVJlcXVlc3Q=');

@$core.Deprecated('Use getPasswordPolicyResponseDescriptor instead')
const GetPasswordPolicyResponse$json = {
  '1': 'GetPasswordPolicyResponse',
  '2': [
    {'1': 'min_length', '3': 1, '4': 1, '5': 5, '10': 'minLength'},
    {'1': 'complexity', '3': 2, '4': 1, '5': 8, '10': 'complexity'},
    {'1': 'history', '3': 3, '4': 1, '5': 5, '10': 'history'},
    {
      '1': 'min_age',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Duration',
      '10': 'minAge'
    },
  ],
};

/// Descriptor for `GetPasswordPolicyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordPolicyResponseDescriptor = $convert.base64Decode(
    'ChlHZXRQYXNzd29yZFBvbGljeVJlc3BvbnNlEh0KCm1pbl9sZW5ndGgYASABKAVSCW1pbkxlbm'
    'd0aBIeCgpjb21wbGV4aXR5GAIgASgIUgpjb21wbGV4aXR5EhgKB2hpc3RvcnkYAyABKAVSB2hp'
    'c3RvcnkSMgoHbWluX2FnZRgEIAEoCzIZLmdvb2dsZS5wcm90b2J1Zi5EdXJhdGlvblIGbWluQW'
    'dl');

@$core.Deprecated('Use listUserContainersRequestDescriptor instead')
const ListUserContainersRequest$json = {
  '1': 'ListUserContainersRequest',
};

/// Descriptor for `ListUserContainersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUserContainersRequestDescriptor =
    $convert.base64Decode('ChlMaXN0VXNlckNvbnRhaW5lcnNSZXF1ZXN0');

@$core.Deprecated('Use listUserContainersResponseDescriptor instead')
const ListUserContainersResponse$json = {
  '1': 'ListUserContainersResponse',
  '2': [
    {'1': 'containers', '3': 1, '4': 3, '5': 9, '10': 'containers'},
  ],
};

/// Descriptor for `ListUserContainersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUserContainersResponseDescriptor =
    $convert.base64Decode(
        'ChpMaXN0VXNlckNvbnRhaW5lcnNSZXNwb25zZRIeCgpjb250YWluZXJzGAEgAygJUgpjb250YW'
        'luZXJz');

@$core.Deprecated('Use updateMyProfileRequestDescriptor instead')
const UpdateMyProfileRequest$json = {
  '1': 'UpdateMyProfileRequest',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
    {
      '1': 'update_mask',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.FieldMask',
      '10': 'updateMask'
    },
  ],
};

/// Descriptor for `UpdateMyProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileRequestDescriptor = $convert.base64Decode(
    'ChZVcGRhdGVNeVByb2ZpbGVSZXF1ZXN0EiYKBHVzZXIYASABKAsyEi5hZG1pbmF4aXMudjEuVX'
    'NlclIEdXNlchI7Cgt1cGRhdGVfbWFzaxgCIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5GaWVsZE1h'
    'c2tSCnVwZGF0ZU1hc2s=');

@$core.Deprecated('Use updateMyProfileResponseDescriptor instead')
const UpdateMyProfileResponse$json = {
  '1': 'UpdateMyProfileResponse',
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

/// Descriptor for `UpdateMyProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMyProfileResponseDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVNeVByb2ZpbGVSZXNwb25zZRImCgR1c2VyGAEgASgLMhIuYWRtaW5heGlzLnYxLl'
        'VzZXJSBHVzZXI=');

@$core.Deprecated('Use proposeUsernameRequestDescriptor instead')
const ProposeUsernameRequest$json = {
  '1': 'ProposeUsernameRequest',
  '2': [
    {'1': 'given_name', '3': 1, '4': 1, '5': 9, '10': 'givenName'},
    {'1': 'surname', '3': 2, '4': 1, '5': 9, '10': 'surname'},
  ],
};

/// Descriptor for `ProposeUsernameRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List proposeUsernameRequestDescriptor =
    $convert.base64Decode(
        'ChZQcm9wb3NlVXNlcm5hbWVSZXF1ZXN0Eh0KCmdpdmVuX25hbWUYASABKAlSCWdpdmVuTmFtZR'
        'IYCgdzdXJuYW1lGAIgASgJUgdzdXJuYW1l');

@$core.Deprecated('Use proposeUsernameResponseDescriptor instead')
const ProposeUsernameResponse$json = {
  '1': 'ProposeUsernameResponse',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'repeated', '3': 2, '4': 1, '5': 8, '10': 'repeated'},
  ],
};

/// Descriptor for `ProposeUsernameResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List proposeUsernameResponseDescriptor =
    $convert.base64Decode(
        'ChdQcm9wb3NlVXNlcm5hbWVSZXNwb25zZRIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSGg'
        'oIcmVwZWF0ZWQYAiABKAhSCHJlcGVhdGVk');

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
      '1': 'ProposeUsername',
      '2': '.adminaxis.v1.ProposeUsernameRequest',
      '3': '.adminaxis.v1.ProposeUsernameResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UpdateUserRoles',
      '2': '.adminaxis.v1.UpdateUserRolesRequest',
      '3': '.adminaxis.v1.UpdateUserRolesResponse'
    },
    {
      '1': 'UpdateUser',
      '2': '.adminaxis.v1.UpdateUserRequest',
      '3': '.adminaxis.v1.UpdateUserResponse'
    },
    {
      '1': 'ResetUserPassword',
      '2': '.adminaxis.v1.ResetUserPasswordRequest',
      '3': '.adminaxis.v1.ResetUserPasswordResponse'
    },
    {
      '1': 'DisableUser',
      '2': '.adminaxis.v1.DisableUserRequest',
      '3': '.adminaxis.v1.DisableUserResponse'
    },
    {
      '1': 'EnableUser',
      '2': '.adminaxis.v1.EnableUserRequest',
      '3': '.adminaxis.v1.EnableUserResponse'
    },
    {
      '1': 'DeleteUser',
      '2': '.adminaxis.v1.DeleteUserRequest',
      '3': '.adminaxis.v1.DeleteUserResponse'
    },
    {
      '1': 'ListUserContainers',
      '2': '.adminaxis.v1.ListUserContainersRequest',
      '3': '.adminaxis.v1.ListUserContainersResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UpdateMyProfile',
      '2': '.adminaxis.v1.UpdateMyProfileRequest',
      '3': '.adminaxis.v1.UpdateMyProfileResponse'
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
  '.adminaxis.v1.ProposeUsernameRequest': ProposeUsernameRequest$json,
  '.adminaxis.v1.ProposeUsernameResponse': ProposeUsernameResponse$json,
  '.adminaxis.v1.UpdateUserRolesRequest': UpdateUserRolesRequest$json,
  '.adminaxis.v1.UpdateUserRolesResponse': UpdateUserRolesResponse$json,
  '.adminaxis.v1.UpdateUserRequest': UpdateUserRequest$json,
  '.google.protobuf.FieldMask': $1.FieldMask$json,
  '.adminaxis.v1.UpdateUserResponse': UpdateUserResponse$json,
  '.adminaxis.v1.ResetUserPasswordRequest': ResetUserPasswordRequest$json,
  '.adminaxis.v1.ResetUserPasswordResponse': ResetUserPasswordResponse$json,
  '.adminaxis.v1.DisableUserRequest': DisableUserRequest$json,
  '.adminaxis.v1.DisableUserResponse': DisableUserResponse$json,
  '.adminaxis.v1.EnableUserRequest': EnableUserRequest$json,
  '.adminaxis.v1.EnableUserResponse': EnableUserResponse$json,
  '.adminaxis.v1.DeleteUserRequest': DeleteUserRequest$json,
  '.adminaxis.v1.DeleteUserResponse': DeleteUserResponse$json,
  '.adminaxis.v1.ListUserContainersRequest': ListUserContainersRequest$json,
  '.adminaxis.v1.ListUserContainersResponse': ListUserContainersResponse$json,
  '.adminaxis.v1.UpdateMyProfileRequest': UpdateMyProfileRequest$json,
  '.adminaxis.v1.UpdateMyProfileResponse': UpdateMyProfileResponse$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJRCglMaXN0VXNlcnMSHi5hZG1pbmF4aXMudjEuTGlzdFVzZXJzUmVxdW'
    'VzdBofLmFkbWluYXhpcy52MS5MaXN0VXNlcnNSZXNwb25zZSIDkAIBEksKB0dldFVzZXISHC5h'
    'ZG1pbmF4aXMudjEuR2V0VXNlclJlcXVlc3QaHS5hZG1pbmF4aXMudjEuR2V0VXNlclJlc3Bvbn'
    'NlIgOQAgESTwoKQ3JlYXRlVXNlchIfLmFkbWluYXhpcy52MS5DcmVhdGVVc2VyUmVxdWVzdBog'
    'LmFkbWluYXhpcy52MS5DcmVhdGVVc2VyUmVzcG9uc2USYwoPUHJvcG9zZVVzZXJuYW1lEiQuYW'
    'RtaW5heGlzLnYxLlByb3Bvc2VVc2VybmFtZVJlcXVlc3QaJS5hZG1pbmF4aXMudjEuUHJvcG9z'
    'ZVVzZXJuYW1lUmVzcG9uc2UiA5ACARJeCg9VcGRhdGVVc2VyUm9sZXMSJC5hZG1pbmF4aXMudj'
    'EuVXBkYXRlVXNlclJvbGVzUmVxdWVzdBolLmFkbWluYXhpcy52MS5VcGRhdGVVc2VyUm9sZXNS'
    'ZXNwb25zZRJPCgpVcGRhdGVVc2VyEh8uYWRtaW5heGlzLnYxLlVwZGF0ZVVzZXJSZXF1ZXN0Gi'
    'AuYWRtaW5heGlzLnYxLlVwZGF0ZVVzZXJSZXNwb25zZRJkChFSZXNldFVzZXJQYXNzd29yZBIm'
    'LmFkbWluYXhpcy52MS5SZXNldFVzZXJQYXNzd29yZFJlcXVlc3QaJy5hZG1pbmF4aXMudjEuUm'
    'VzZXRVc2VyUGFzc3dvcmRSZXNwb25zZRJSCgtEaXNhYmxlVXNlchIgLmFkbWluYXhpcy52MS5E'
    'aXNhYmxlVXNlclJlcXVlc3QaIS5hZG1pbmF4aXMudjEuRGlzYWJsZVVzZXJSZXNwb25zZRJPCg'
    'pFbmFibGVVc2VyEh8uYWRtaW5heGlzLnYxLkVuYWJsZVVzZXJSZXF1ZXN0GiAuYWRtaW5heGlz'
    'LnYxLkVuYWJsZVVzZXJSZXNwb25zZRJPCgpEZWxldGVVc2VyEh8uYWRtaW5heGlzLnYxLkRlbG'
    'V0ZVVzZXJSZXF1ZXN0GiAuYWRtaW5heGlzLnYxLkRlbGV0ZVVzZXJSZXNwb25zZRJsChJMaXN0'
    'VXNlckNvbnRhaW5lcnMSJy5hZG1pbmF4aXMudjEuTGlzdFVzZXJDb250YWluZXJzUmVxdWVzdB'
    'ooLmFkbWluYXhpcy52MS5MaXN0VXNlckNvbnRhaW5lcnNSZXNwb25zZSIDkAIBEl4KD1VwZGF0'
    'ZU15UHJvZmlsZRIkLmFkbWluYXhpcy52MS5VcGRhdGVNeVByb2ZpbGVSZXF1ZXN0GiUuYWRtaW'
    '5heGlzLnYxLlVwZGF0ZU15UHJvZmlsZVJlc3BvbnNl');
