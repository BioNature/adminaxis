// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/auth.proto.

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

import 'package:protobuf/well_known_types/google/protobuf/duration.pbjson.dart'
    as $2;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pbjson.dart'
    as $0;

import 'user.pbjson.dart' as $1;

@$core.Deprecated('Use changePasswordRequestDescriptor instead')
const ChangePasswordRequest$json = {
  '1': 'ChangePasswordRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'current_password', '3': 2, '4': 1, '5': 9, '10': 'currentPassword'},
    {'1': 'new_password', '3': 3, '4': 1, '5': 9, '10': 'newPassword'},
  ],
};

/// Descriptor for `ChangePasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List changePasswordRequestDescriptor = $convert.base64Decode(
    'ChVDaGFuZ2VQYXNzd29yZFJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEikKEG'
    'N1cnJlbnRfcGFzc3dvcmQYAiABKAlSD2N1cnJlbnRQYXNzd29yZBIhCgxuZXdfcGFzc3dvcmQY'
    'AyABKAlSC25ld1Bhc3N3b3Jk');

@$core.Deprecated('Use changePasswordResponseDescriptor instead')
const ChangePasswordResponse$json = {
  '1': 'ChangePasswordResponse',
};

/// Descriptor for `ChangePasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List changePasswordResponseDescriptor =
    $convert.base64Decode('ChZDaGFuZ2VQYXNzd29yZFJlc3BvbnNl');

@$core.Deprecated('Use loginRequestDescriptor instead')
const LoginRequest$json = {
  '1': 'LoginRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `LoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginRequestDescriptor = $convert.base64Decode(
    'CgxMb2dpblJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEhoKCHBhc3N3b3JkGA'
    'IgASgJUghwYXNzd29yZA==');

@$core.Deprecated('Use loginResponseDescriptor instead')
const LoginResponse$json = {
  '1': 'LoginResponse',
  '2': [
    {'1': 'session_token', '3': 1, '4': 1, '5': 9, '10': 'sessionToken'},
    {
      '1': 'expire_time',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
    {
      '1': 'user',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
    {'1': 'permissions', '3': 4, '4': 3, '5': 9, '10': 'permissions'},
  ],
};

/// Descriptor for `LoginResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginResponseDescriptor = $convert.base64Decode(
    'Cg1Mb2dpblJlc3BvbnNlEiMKDXNlc3Npb25fdG9rZW4YASABKAlSDHNlc3Npb25Ub2tlbhI7Cg'
    'tleHBpcmVfdGltZRgCIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCmV4cGlyZVRp'
    'bWUSJgoEdXNlchgDIAEoCzISLmFkbWluYXhpcy52MS5Vc2VyUgR1c2VyEiAKC3Blcm1pc3Npb2'
    '5zGAQgAygJUgtwZXJtaXNzaW9ucw==');

@$core.Deprecated('Use logoutRequestDescriptor instead')
const LogoutRequest$json = {
  '1': 'LogoutRequest',
};

/// Descriptor for `LogoutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logoutRequestDescriptor =
    $convert.base64Decode('Cg1Mb2dvdXRSZXF1ZXN0');

@$core.Deprecated('Use logoutResponseDescriptor instead')
const LogoutResponse$json = {
  '1': 'LogoutResponse',
};

/// Descriptor for `LogoutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logoutResponseDescriptor =
    $convert.base64Decode('Cg5Mb2dvdXRSZXNwb25zZQ==');

@$core.Deprecated('Use whoAmIRequestDescriptor instead')
const WhoAmIRequest$json = {
  '1': 'WhoAmIRequest',
};

/// Descriptor for `WhoAmIRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List whoAmIRequestDescriptor =
    $convert.base64Decode('Cg1XaG9BbUlSZXF1ZXN0');

@$core.Deprecated('Use whoAmIResponseDescriptor instead')
const WhoAmIResponse$json = {
  '1': 'WhoAmIResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.User',
      '10': 'user'
    },
    {'1': 'permissions', '3': 2, '4': 3, '5': 9, '10': 'permissions'},
  ],
};

/// Descriptor for `WhoAmIResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List whoAmIResponseDescriptor = $convert.base64Decode(
    'Cg5XaG9BbUlSZXNwb25zZRImCgR1c2VyGAEgASgLMhIuYWRtaW5heGlzLnYxLlVzZXJSBHVzZX'
    'ISIAoLcGVybWlzc2lvbnMYAiADKAlSC3Blcm1pc3Npb25z');

const $core.Map<$core.String, $core.dynamic> AuthServiceBase$json = {
  '1': 'AuthService',
  '2': [
    {
      '1': 'Login',
      '2': '.adminaxis.v1.LoginRequest',
      '3': '.adminaxis.v1.LoginResponse'
    },
    {
      '1': 'Logout',
      '2': '.adminaxis.v1.LogoutRequest',
      '3': '.adminaxis.v1.LogoutResponse'
    },
    {
      '1': 'WhoAmI',
      '2': '.adminaxis.v1.WhoAmIRequest',
      '3': '.adminaxis.v1.WhoAmIResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ChangePassword',
      '2': '.adminaxis.v1.ChangePasswordRequest',
      '3': '.adminaxis.v1.ChangePasswordResponse'
    },
    {
      '1': 'GetPasswordPolicy',
      '2': '.adminaxis.v1.GetPasswordPolicyRequest',
      '3': '.adminaxis.v1.GetPasswordPolicyResponse',
      '4': {'34': 1},
    },
  ],
};

@$core.Deprecated('Use authServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    AuthServiceBase$messageJson = {
  '.adminaxis.v1.LoginRequest': LoginRequest$json,
  '.adminaxis.v1.LoginResponse': LoginResponse$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.User': $1.User$json,
  '.adminaxis.v1.LogoutRequest': LogoutRequest$json,
  '.adminaxis.v1.LogoutResponse': LogoutResponse$json,
  '.adminaxis.v1.WhoAmIRequest': WhoAmIRequest$json,
  '.adminaxis.v1.WhoAmIResponse': WhoAmIResponse$json,
  '.adminaxis.v1.ChangePasswordRequest': ChangePasswordRequest$json,
  '.adminaxis.v1.ChangePasswordResponse': ChangePasswordResponse$json,
  '.adminaxis.v1.GetPasswordPolicyRequest': $1.GetPasswordPolicyRequest$json,
  '.adminaxis.v1.GetPasswordPolicyResponse': $1.GetPasswordPolicyResponse$json,
  '.google.protobuf.Duration': $2.Duration$json,
};

/// Descriptor for `AuthService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List authServiceDescriptor = $convert.base64Decode(
    'CgtBdXRoU2VydmljZRJACgVMb2dpbhIaLmFkbWluYXhpcy52MS5Mb2dpblJlcXVlc3QaGy5hZG'
    '1pbmF4aXMudjEuTG9naW5SZXNwb25zZRJDCgZMb2dvdXQSGy5hZG1pbmF4aXMudjEuTG9nb3V0'
    'UmVxdWVzdBocLmFkbWluYXhpcy52MS5Mb2dvdXRSZXNwb25zZRJICgZXaG9BbUkSGy5hZG1pbm'
    'F4aXMudjEuV2hvQW1JUmVxdWVzdBocLmFkbWluYXhpcy52MS5XaG9BbUlSZXNwb25zZSIDkAIB'
    'ElsKDkNoYW5nZVBhc3N3b3JkEiMuYWRtaW5heGlzLnYxLkNoYW5nZVBhc3N3b3JkUmVxdWVzdB'
    'okLmFkbWluYXhpcy52MS5DaGFuZ2VQYXNzd29yZFJlc3BvbnNlEmkKEUdldFBhc3N3b3JkUG9s'
    'aWN5EiYuYWRtaW5heGlzLnYxLkdldFBhc3N3b3JkUG9saWN5UmVxdWVzdBonLmFkbWluYXhpcy'
    '52MS5HZXRQYXNzd29yZFBvbGljeVJlc3BvbnNlIgOQAgE=');
