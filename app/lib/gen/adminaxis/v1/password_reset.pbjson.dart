// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/password_reset.proto.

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

@$core.Deprecated('Use getPasswordResetOptionsRequestDescriptor instead')
const GetPasswordResetOptionsRequest$json = {
  '1': 'GetPasswordResetOptionsRequest',
};

/// Descriptor for `GetPasswordResetOptionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordResetOptionsRequestDescriptor =
    $convert.base64Decode('Ch5HZXRQYXNzd29yZFJlc2V0T3B0aW9uc1JlcXVlc3Q=');

@$core.Deprecated('Use getPasswordResetOptionsResponseDescriptor instead')
const GetPasswordResetOptionsResponse$json = {
  '1': 'GetPasswordResetOptionsResponse',
  '2': [
    {'1': 'sms_available', '3': 1, '4': 1, '5': 8, '10': 'smsAvailable'},
    {'1': 'email_available', '3': 2, '4': 1, '5': 8, '10': 'emailAvailable'},
  ],
};

/// Descriptor for `GetPasswordResetOptionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordResetOptionsResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRQYXNzd29yZFJlc2V0T3B0aW9uc1Jlc3BvbnNlEiMKDXNtc19hdmFpbGFibGUYASABKA'
        'hSDHNtc0F2YWlsYWJsZRInCg9lbWFpbF9hdmFpbGFibGUYAiABKAhSDmVtYWlsQXZhaWxhYmxl');

@$core.Deprecated('Use sendPasswordResetLinkRequestDescriptor instead')
const SendPasswordResetLinkRequest$json = {
  '1': 'SendPasswordResetLinkRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `SendPasswordResetLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendPasswordResetLinkRequestDescriptor =
    $convert.base64Decode(
        'ChxTZW5kUGFzc3dvcmRSZXNldExpbmtSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2Vybm'
        'FtZQ==');

@$core.Deprecated('Use sendPasswordResetLinkResponseDescriptor instead')
const SendPasswordResetLinkResponse$json = {
  '1': 'SendPasswordResetLinkResponse',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'expire_time',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
  ],
};

/// Descriptor for `SendPasswordResetLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendPasswordResetLinkResponseDescriptor =
    $convert.base64Decode(
        'Ch1TZW5kUGFzc3dvcmRSZXNldExpbmtSZXNwb25zZRIUCgVlbWFpbBgBIAEoCVIFZW1haWwSOw'
        'oLZXhwaXJlX3RpbWUYAiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgpleHBpcmVU'
        'aW1l');

@$core.Deprecated('Use startSmsPasswordResetRequestDescriptor instead')
const StartSmsPasswordResetRequest$json = {
  '1': 'StartSmsPasswordResetRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `StartSmsPasswordResetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startSmsPasswordResetRequestDescriptor =
    $convert.base64Decode(
        'ChxTdGFydFNtc1Bhc3N3b3JkUmVzZXRSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2Vybm'
        'FtZQ==');

@$core.Deprecated('Use startSmsPasswordResetResponseDescriptor instead')
const StartSmsPasswordResetResponse$json = {
  '1': 'StartSmsPasswordResetResponse',
};

/// Descriptor for `StartSmsPasswordResetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startSmsPasswordResetResponseDescriptor =
    $convert.base64Decode('Ch1TdGFydFNtc1Bhc3N3b3JkUmVzZXRSZXNwb25zZQ==');

@$core.Deprecated('Use verifySmsPasswordResetRequestDescriptor instead')
const VerifySmsPasswordResetRequest$json = {
  '1': 'VerifySmsPasswordResetRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `VerifySmsPasswordResetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifySmsPasswordResetRequestDescriptor =
    $convert.base64Decode(
        'Ch1WZXJpZnlTbXNQYXNzd29yZFJlc2V0UmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm'
        '5hbWUSEgoEY29kZRgCIAEoCVIEY29kZQ==');

@$core.Deprecated('Use verifySmsPasswordResetResponseDescriptor instead')
const VerifySmsPasswordResetResponse$json = {
  '1': 'VerifySmsPasswordResetResponse',
  '2': [
    {'1': 'reset_token', '3': 1, '4': 1, '5': 9, '10': 'resetToken'},
    {
      '1': 'expire_time',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
  ],
};

/// Descriptor for `VerifySmsPasswordResetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifySmsPasswordResetResponseDescriptor =
    $convert.base64Decode(
        'Ch5WZXJpZnlTbXNQYXNzd29yZFJlc2V0UmVzcG9uc2USHwoLcmVzZXRfdG9rZW4YASABKAlSCn'
        'Jlc2V0VG9rZW4SOwoLZXhwaXJlX3RpbWUYAiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0'
        'YW1wUgpleHBpcmVUaW1l');

@$core.Deprecated('Use getPasswordResetRequestDescriptor instead')
const GetPasswordResetRequest$json = {
  '1': 'GetPasswordResetRequest',
  '2': [
    {'1': 'reset_token', '3': 1, '4': 1, '5': 9, '10': 'resetToken'},
  ],
};

/// Descriptor for `GetPasswordResetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordResetRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRQYXNzd29yZFJlc2V0UmVxdWVzdBIfCgtyZXNldF90b2tlbhgBIAEoCVIKcmVzZXRUb2'
        'tlbg==');

@$core.Deprecated('Use getPasswordResetResponseDescriptor instead')
const GetPasswordResetResponse$json = {
  '1': 'GetPasswordResetResponse',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {
      '1': 'expire_time',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
  ],
};

/// Descriptor for `GetPasswordResetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPasswordResetResponseDescriptor = $convert.base64Decode(
    'ChhHZXRQYXNzd29yZFJlc2V0UmVzcG9uc2USGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEi'
    'EKDGRpc3BsYXlfbmFtZRgCIAEoCVILZGlzcGxheU5hbWUSOwoLZXhwaXJlX3RpbWUYAyABKAsy'
    'Gi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgpleHBpcmVUaW1l');

@$core.Deprecated('Use completePasswordResetRequestDescriptor instead')
const CompletePasswordResetRequest$json = {
  '1': 'CompletePasswordResetRequest',
  '2': [
    {'1': 'reset_token', '3': 1, '4': 1, '5': 9, '10': 'resetToken'},
    {'1': 'new_password', '3': 2, '4': 1, '5': 9, '10': 'newPassword'},
  ],
};

/// Descriptor for `CompletePasswordResetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completePasswordResetRequestDescriptor =
    $convert.base64Decode(
        'ChxDb21wbGV0ZVBhc3N3b3JkUmVzZXRSZXF1ZXN0Eh8KC3Jlc2V0X3Rva2VuGAEgASgJUgpyZX'
        'NldFRva2VuEiEKDG5ld19wYXNzd29yZBgCIAEoCVILbmV3UGFzc3dvcmQ=');

@$core.Deprecated('Use completePasswordResetResponseDescriptor instead')
const CompletePasswordResetResponse$json = {
  '1': 'CompletePasswordResetResponse',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `CompletePasswordResetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completePasswordResetResponseDescriptor =
    $convert.base64Decode(
        'Ch1Db21wbGV0ZVBhc3N3b3JkUmVzZXRSZXNwb25zZRIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm'
        '5hbWU=');

const $core.Map<$core.String, $core.dynamic> PasswordResetServiceBase$json = {
  '1': 'PasswordResetService',
  '2': [
    {
      '1': 'GetPasswordResetOptions',
      '2': '.adminaxis.v1.GetPasswordResetOptionsRequest',
      '3': '.adminaxis.v1.GetPasswordResetOptionsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SendPasswordResetLink',
      '2': '.adminaxis.v1.SendPasswordResetLinkRequest',
      '3': '.adminaxis.v1.SendPasswordResetLinkResponse'
    },
    {
      '1': 'StartSmsPasswordReset',
      '2': '.adminaxis.v1.StartSmsPasswordResetRequest',
      '3': '.adminaxis.v1.StartSmsPasswordResetResponse'
    },
    {
      '1': 'VerifySmsPasswordReset',
      '2': '.adminaxis.v1.VerifySmsPasswordResetRequest',
      '3': '.adminaxis.v1.VerifySmsPasswordResetResponse'
    },
    {
      '1': 'GetPasswordReset',
      '2': '.adminaxis.v1.GetPasswordResetRequest',
      '3': '.adminaxis.v1.GetPasswordResetResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CompletePasswordReset',
      '2': '.adminaxis.v1.CompletePasswordResetRequest',
      '3': '.adminaxis.v1.CompletePasswordResetResponse'
    },
  ],
};

@$core.Deprecated('Use passwordResetServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    PasswordResetServiceBase$messageJson = {
  '.adminaxis.v1.GetPasswordResetOptionsRequest':
      GetPasswordResetOptionsRequest$json,
  '.adminaxis.v1.GetPasswordResetOptionsResponse':
      GetPasswordResetOptionsResponse$json,
  '.adminaxis.v1.SendPasswordResetLinkRequest':
      SendPasswordResetLinkRequest$json,
  '.adminaxis.v1.SendPasswordResetLinkResponse':
      SendPasswordResetLinkResponse$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.StartSmsPasswordResetRequest':
      StartSmsPasswordResetRequest$json,
  '.adminaxis.v1.StartSmsPasswordResetResponse':
      StartSmsPasswordResetResponse$json,
  '.adminaxis.v1.VerifySmsPasswordResetRequest':
      VerifySmsPasswordResetRequest$json,
  '.adminaxis.v1.VerifySmsPasswordResetResponse':
      VerifySmsPasswordResetResponse$json,
  '.adminaxis.v1.GetPasswordResetRequest': GetPasswordResetRequest$json,
  '.adminaxis.v1.GetPasswordResetResponse': GetPasswordResetResponse$json,
  '.adminaxis.v1.CompletePasswordResetRequest':
      CompletePasswordResetRequest$json,
  '.adminaxis.v1.CompletePasswordResetResponse':
      CompletePasswordResetResponse$json,
};

/// Descriptor for `PasswordResetService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List passwordResetServiceDescriptor = $convert.base64Decode(
    'ChRQYXNzd29yZFJlc2V0U2VydmljZRJ7ChdHZXRQYXNzd29yZFJlc2V0T3B0aW9ucxIsLmFkbW'
    'luYXhpcy52MS5HZXRQYXNzd29yZFJlc2V0T3B0aW9uc1JlcXVlc3QaLS5hZG1pbmF4aXMudjEu'
    'R2V0UGFzc3dvcmRSZXNldE9wdGlvbnNSZXNwb25zZSIDkAIBEnAKFVNlbmRQYXNzd29yZFJlc2'
    'V0TGluaxIqLmFkbWluYXhpcy52MS5TZW5kUGFzc3dvcmRSZXNldExpbmtSZXF1ZXN0GisuYWRt'
    'aW5heGlzLnYxLlNlbmRQYXNzd29yZFJlc2V0TGlua1Jlc3BvbnNlEnAKFVN0YXJ0U21zUGFzc3'
    'dvcmRSZXNldBIqLmFkbWluYXhpcy52MS5TdGFydFNtc1Bhc3N3b3JkUmVzZXRSZXF1ZXN0Gisu'
    'YWRtaW5heGlzLnYxLlN0YXJ0U21zUGFzc3dvcmRSZXNldFJlc3BvbnNlEnMKFlZlcmlmeVNtc1'
    'Bhc3N3b3JkUmVzZXQSKy5hZG1pbmF4aXMudjEuVmVyaWZ5U21zUGFzc3dvcmRSZXNldFJlcXVl'
    'c3QaLC5hZG1pbmF4aXMudjEuVmVyaWZ5U21zUGFzc3dvcmRSZXNldFJlc3BvbnNlEmYKEEdldF'
    'Bhc3N3b3JkUmVzZXQSJS5hZG1pbmF4aXMudjEuR2V0UGFzc3dvcmRSZXNldFJlcXVlc3QaJi5h'
    'ZG1pbmF4aXMudjEuR2V0UGFzc3dvcmRSZXNldFJlc3BvbnNlIgOQAgEScAoVQ29tcGxldGVQYX'
    'Nzd29yZFJlc2V0EiouYWRtaW5heGlzLnYxLkNvbXBsZXRlUGFzc3dvcmRSZXNldFJlcXVlc3Qa'
    'Ky5hZG1pbmF4aXMudjEuQ29tcGxldGVQYXNzd29yZFJlc2V0UmVzcG9uc2U=');
