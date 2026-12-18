// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/role.proto.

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

@$core.Deprecated('Use roleGroupStateDescriptor instead')
const RoleGroupState$json = {
  '1': 'RoleGroupState',
  '2': [
    {'1': 'ROLE_GROUP_STATE_UNSPECIFIED', '2': 0},
    {'1': 'ROLE_GROUP_STATE_MANAGED', '2': 1},
    {'1': 'ROLE_GROUP_STATE_EXISTS', '2': 2},
    {'1': 'ROLE_GROUP_STATE_MISSING', '2': 3},
    {'1': 'ROLE_GROUP_STATE_UNKNOWN', '2': 4},
  ],
};

/// Descriptor for `RoleGroupState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List roleGroupStateDescriptor = $convert.base64Decode(
    'Cg5Sb2xlR3JvdXBTdGF0ZRIgChxST0xFX0dST1VQX1NUQVRFX1VOU1BFQ0lGSUVEEAASHAoYUk'
    '9MRV9HUk9VUF9TVEFURV9NQU5BR0VEEAESGwoXUk9MRV9HUk9VUF9TVEFURV9FWElTVFMQAhIc'
    'ChhST0xFX0dST1VQX1NUQVRFX01JU1NJTkcQAxIcChhST0xFX0dST1VQX1NUQVRFX1VOS05PV0'
    '4QBA==');

@$core.Deprecated('Use moduleDescriptor instead')
const Module$json = {
  '1': 'Module',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {
      '1': 'permissions',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.Permission',
      '10': 'permissions'
    },
  ],
};

/// Descriptor for `Module`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moduleDescriptor = $convert.base64Decode(
    'CgZNb2R1bGUSDgoCaWQYASABKAlSAmlkEiEKDGRpc3BsYXlfbmFtZRgCIAEoCVILZGlzcGxheU'
    '5hbWUSOgoLcGVybWlzc2lvbnMYAyADKAsyGC5hZG1pbmF4aXMudjEuUGVybWlzc2lvblILcGVy'
    'bWlzc2lvbnM=');

@$core.Deprecated('Use permissionDescriptor instead')
const Permission$json = {
  '1': 'Permission',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
  ],
};

/// Descriptor for `Permission`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List permissionDescriptor = $convert.base64Decode(
    'CgpQZXJtaXNzaW9uEg4KAmlkGAEgASgJUgJpZBIhCgxkaXNwbGF5X25hbWUYAiABKAlSC2Rpc3'
    'BsYXlOYW1l');

@$core.Deprecated('Use roleDescriptor instead')
const Role$json = {
  '1': 'Role',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 2, '4': 1, '5': 9, '10': 'description'},
    {'1': 'permissions', '3': 3, '4': 3, '5': 9, '10': 'permissions'},
    {'1': 'all_permissions', '3': 4, '4': 1, '5': 8, '10': 'allPermissions'},
    {'1': 'builtin', '3': 5, '4': 1, '5': 8, '10': 'builtin'},
    {'1': 'member_count', '3': 6, '4': 1, '5': 5, '10': 'memberCount'},
    {
      '1': 'create_time',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createTime'
    },
    {
      '1': 'update_time',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updateTime'
    },
    {
      '1': 'group_state',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.RoleGroupState',
      '10': 'groupState'
    },
  ],
};

/// Descriptor for `Role`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List roleDescriptor = $convert.base64Decode(
    'CgRSb2xlEhIKBG5hbWUYASABKAlSBG5hbWUSIAoLZGVzY3JpcHRpb24YAiABKAlSC2Rlc2NyaX'
    'B0aW9uEiAKC3Blcm1pc3Npb25zGAMgAygJUgtwZXJtaXNzaW9ucxInCg9hbGxfcGVybWlzc2lv'
    'bnMYBCABKAhSDmFsbFBlcm1pc3Npb25zEhgKB2J1aWx0aW4YBSABKAhSB2J1aWx0aW4SIQoMbW'
    'VtYmVyX2NvdW50GAYgASgFUgttZW1iZXJDb3VudBI7CgtjcmVhdGVfdGltZRgHIAEoCzIaLmdv'
    'b2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCmNyZWF0ZVRpbWUSOwoLdXBkYXRlX3RpbWUYCCABKA'
    'syGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgp1cGRhdGVUaW1lEj0KC2dyb3VwX3N0YXRl'
    'GAkgASgOMhwuYWRtaW5heGlzLnYxLlJvbGVHcm91cFN0YXRlUgpncm91cFN0YXRl');

@$core.Deprecated('Use listPermissionsRequestDescriptor instead')
const ListPermissionsRequest$json = {
  '1': 'ListPermissionsRequest',
};

/// Descriptor for `ListPermissionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPermissionsRequestDescriptor =
    $convert.base64Decode('ChZMaXN0UGVybWlzc2lvbnNSZXF1ZXN0');

@$core.Deprecated('Use listPermissionsResponseDescriptor instead')
const ListPermissionsResponse$json = {
  '1': 'ListPermissionsResponse',
  '2': [
    {
      '1': 'modules',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.Module',
      '10': 'modules'
    },
  ],
};

/// Descriptor for `ListPermissionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPermissionsResponseDescriptor =
    $convert.base64Decode(
        'ChdMaXN0UGVybWlzc2lvbnNSZXNwb25zZRIuCgdtb2R1bGVzGAEgAygLMhQuYWRtaW5heGlzLn'
        'YxLk1vZHVsZVIHbW9kdWxlcw==');

@$core.Deprecated('Use listRolesRequestDescriptor instead')
const ListRolesRequest$json = {
  '1': 'ListRolesRequest',
};

/// Descriptor for `ListRolesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRolesRequestDescriptor =
    $convert.base64Decode('ChBMaXN0Um9sZXNSZXF1ZXN0');

@$core.Deprecated('Use listRolesResponseDescriptor instead')
const ListRolesResponse$json = {
  '1': 'ListRolesResponse',
  '2': [
    {
      '1': 'roles',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'roles'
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

/// Descriptor for `ListRolesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRolesResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0Um9sZXNSZXNwb25zZRIoCgVyb2xlcxgBIAMoCzISLmFkbWluYXhpcy52MS5Sb2xlUg'
    'Vyb2xlcxIzChVkaXJlY3RvcnlfdW5hdmFpbGFibGUYAiABKAhSFGRpcmVjdG9yeVVuYXZhaWxh'
    'Ymxl');

@$core.Deprecated('Use getRoleRequestDescriptor instead')
const GetRoleRequest$json = {
  '1': 'GetRoleRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `GetRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRoleRequestDescriptor =
    $convert.base64Decode('Cg5HZXRSb2xlUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1l');

@$core.Deprecated('Use getRoleResponseDescriptor instead')
const GetRoleResponse$json = {
  '1': 'GetRoleResponse',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'role'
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

/// Descriptor for `GetRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRoleResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRSb2xlUmVzcG9uc2USJgoEcm9sZRgBIAEoCzISLmFkbWluYXhpcy52MS5Sb2xlUgRyb2'
    'xlEjMKFWRpcmVjdG9yeV91bmF2YWlsYWJsZRgCIAEoCFIUZGlyZWN0b3J5VW5hdmFpbGFibGU=');

@$core.Deprecated('Use createRoleRequestDescriptor instead')
const CreateRoleRequest$json = {
  '1': 'CreateRoleRequest',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'role'
    },
  ],
};

/// Descriptor for `CreateRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createRoleRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVSb2xlUmVxdWVzdBImCgRyb2xlGAEgASgLMhIuYWRtaW5heGlzLnYxLlJvbGVSBH'
    'JvbGU=');

@$core.Deprecated('Use createRoleResponseDescriptor instead')
const CreateRoleResponse$json = {
  '1': 'CreateRoleResponse',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'role'
    },
  ],
};

/// Descriptor for `CreateRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createRoleResponseDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVSb2xlUmVzcG9uc2USJgoEcm9sZRgBIAEoCzISLmFkbWluYXhpcy52MS5Sb2xlUg'
    'Ryb2xl');

@$core.Deprecated('Use updateRoleRequestDescriptor instead')
const UpdateRoleRequest$json = {
  '1': 'UpdateRoleRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'role',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'role'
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

/// Descriptor for `UpdateRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateRoleRequestDescriptor = $convert.base64Decode(
    'ChFVcGRhdGVSb2xlUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1lEiYKBHJvbGUYAiABKAsyEi'
    '5hZG1pbmF4aXMudjEuUm9sZVIEcm9sZRI7Cgt1cGRhdGVfbWFzaxgDIAEoCzIaLmdvb2dsZS5w'
    'cm90b2J1Zi5GaWVsZE1hc2tSCnVwZGF0ZU1hc2s=');

@$core.Deprecated('Use updateRoleResponseDescriptor instead')
const UpdateRoleResponse$json = {
  '1': 'UpdateRoleResponse',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.Role',
      '10': 'role'
    },
  ],
};

/// Descriptor for `UpdateRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateRoleResponseDescriptor = $convert.base64Decode(
    'ChJVcGRhdGVSb2xlUmVzcG9uc2USJgoEcm9sZRgBIAEoCzISLmFkbWluYXhpcy52MS5Sb2xlUg'
    'Ryb2xl');

@$core.Deprecated('Use deleteRoleRequestDescriptor instead')
const DeleteRoleRequest$json = {
  '1': 'DeleteRoleRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'force', '3': 2, '4': 1, '5': 8, '10': 'force'},
  ],
};

/// Descriptor for `DeleteRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteRoleRequestDescriptor = $convert.base64Decode(
    'ChFEZWxldGVSb2xlUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1lEhQKBWZvcmNlGAIgASgIUg'
    'Vmb3JjZQ==');

@$core.Deprecated('Use deleteRoleResponseDescriptor instead')
const DeleteRoleResponse$json = {
  '1': 'DeleteRoleResponse',
};

/// Descriptor for `DeleteRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteRoleResponseDescriptor =
    $convert.base64Decode('ChJEZWxldGVSb2xlUmVzcG9uc2U=');

const $core.Map<$core.String, $core.dynamic> RoleServiceBase$json = {
  '1': 'RoleService',
  '2': [
    {
      '1': 'ListPermissions',
      '2': '.adminaxis.v1.ListPermissionsRequest',
      '3': '.adminaxis.v1.ListPermissionsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListRoles',
      '2': '.adminaxis.v1.ListRolesRequest',
      '3': '.adminaxis.v1.ListRolesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetRole',
      '2': '.adminaxis.v1.GetRoleRequest',
      '3': '.adminaxis.v1.GetRoleResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CreateRole',
      '2': '.adminaxis.v1.CreateRoleRequest',
      '3': '.adminaxis.v1.CreateRoleResponse'
    },
    {
      '1': 'UpdateRole',
      '2': '.adminaxis.v1.UpdateRoleRequest',
      '3': '.adminaxis.v1.UpdateRoleResponse'
    },
    {
      '1': 'DeleteRole',
      '2': '.adminaxis.v1.DeleteRoleRequest',
      '3': '.adminaxis.v1.DeleteRoleResponse'
    },
  ],
};

@$core.Deprecated('Use roleServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    RoleServiceBase$messageJson = {
  '.adminaxis.v1.ListPermissionsRequest': ListPermissionsRequest$json,
  '.adminaxis.v1.ListPermissionsResponse': ListPermissionsResponse$json,
  '.adminaxis.v1.Module': Module$json,
  '.adminaxis.v1.Permission': Permission$json,
  '.adminaxis.v1.ListRolesRequest': ListRolesRequest$json,
  '.adminaxis.v1.ListRolesResponse': ListRolesResponse$json,
  '.adminaxis.v1.Role': Role$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.GetRoleRequest': GetRoleRequest$json,
  '.adminaxis.v1.GetRoleResponse': GetRoleResponse$json,
  '.adminaxis.v1.CreateRoleRequest': CreateRoleRequest$json,
  '.adminaxis.v1.CreateRoleResponse': CreateRoleResponse$json,
  '.adminaxis.v1.UpdateRoleRequest': UpdateRoleRequest$json,
  '.google.protobuf.FieldMask': $1.FieldMask$json,
  '.adminaxis.v1.UpdateRoleResponse': UpdateRoleResponse$json,
  '.adminaxis.v1.DeleteRoleRequest': DeleteRoleRequest$json,
  '.adminaxis.v1.DeleteRoleResponse': DeleteRoleResponse$json,
};

/// Descriptor for `RoleService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List roleServiceDescriptor = $convert.base64Decode(
    'CgtSb2xlU2VydmljZRJjCg9MaXN0UGVybWlzc2lvbnMSJC5hZG1pbmF4aXMudjEuTGlzdFBlcm'
    '1pc3Npb25zUmVxdWVzdBolLmFkbWluYXhpcy52MS5MaXN0UGVybWlzc2lvbnNSZXNwb25zZSID'
    'kAIBElEKCUxpc3RSb2xlcxIeLmFkbWluYXhpcy52MS5MaXN0Um9sZXNSZXF1ZXN0Gh8uYWRtaW'
    '5heGlzLnYxLkxpc3RSb2xlc1Jlc3BvbnNlIgOQAgESSwoHR2V0Um9sZRIcLmFkbWluYXhpcy52'
    'MS5HZXRSb2xlUmVxdWVzdBodLmFkbWluYXhpcy52MS5HZXRSb2xlUmVzcG9uc2UiA5ACARJPCg'
    'pDcmVhdGVSb2xlEh8uYWRtaW5heGlzLnYxLkNyZWF0ZVJvbGVSZXF1ZXN0GiAuYWRtaW5heGlz'
    'LnYxLkNyZWF0ZVJvbGVSZXNwb25zZRJPCgpVcGRhdGVSb2xlEh8uYWRtaW5heGlzLnYxLlVwZG'
    'F0ZVJvbGVSZXF1ZXN0GiAuYWRtaW5heGlzLnYxLlVwZGF0ZVJvbGVSZXNwb25zZRJPCgpEZWxl'
    'dGVSb2xlEh8uYWRtaW5heGlzLnYxLkRlbGV0ZVJvbGVSZXF1ZXN0GiAuYWRtaW5heGlzLnYxLk'
    'RlbGV0ZVJvbGVSZXNwb25zZQ==');
