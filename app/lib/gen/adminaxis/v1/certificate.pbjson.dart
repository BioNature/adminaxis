// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/certificate.proto.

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

@$core.Deprecated('Use certificateAuthorityStateDescriptor instead')
const CertificateAuthorityState$json = {
  '1': 'CertificateAuthorityState',
  '2': [
    {'1': 'CERTIFICATE_AUTHORITY_STATE_UNSPECIFIED', '2': 0},
    {'1': 'CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED', '2': 1},
    {'1': 'CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP', '2': 2},
    {'1': 'CERTIFICATE_AUTHORITY_STATE_ACTIVE', '2': 3},
  ],
};

/// Descriptor for `CertificateAuthorityState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List certificateAuthorityStateDescriptor = $convert.base64Decode(
    'ChlDZXJ0aWZpY2F0ZUF1dGhvcml0eVN0YXRlEisKJ0NFUlRJRklDQVRFX0FVVEhPUklUWV9TVE'
    'FURV9VTlNQRUNJRklFRBAAEi8KK0NFUlRJRklDQVRFX0FVVEhPUklUWV9TVEFURV9OT1RfSU5J'
    'VElBTElaRUQQARIuCipDRVJUSUZJQ0FURV9BVVRIT1JJVFlfU1RBVEVfUEVORElOR19CQUNLVV'
    'AQAhImCiJDRVJUSUZJQ0FURV9BVVRIT1JJVFlfU1RBVEVfQUNUSVZFEAM=');

@$core.Deprecated('Use certificateAuthorityDescriptor instead')
const CertificateAuthority$json = {
  '1': 'CertificateAuthority',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.CertificateAuthorityState',
      '10': 'state'
    },
    {'1': 'domain', '3': 2, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'directory_domain', '3': 3, '4': 1, '5': 9, '10': 'directoryDomain'},
    {'1': 'root_cert_pem', '3': 4, '4': 1, '5': 9, '10': 'rootCertPem'},
    {'1': 'root_fingerprint', '3': 5, '4': 1, '5': 9, '10': 'rootFingerprint'},
    {
      '1': 'root_expire_time',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'rootExpireTime'
    },
    {
      '1': 'intermediate_expire_time',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'intermediateExpireTime'
    },
    {'1': 'initialized_by', '3': 8, '4': 1, '5': 9, '10': 'initializedBy'},
    {
      '1': 'initialize_time',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'initializeTime'
    },
    {
      '1': 'activate_time',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'activateTime'
    },
    {'1': 'service_error', '3': 11, '4': 1, '5': 9, '10': 'serviceError'},
    {
      '1': 'panel_certificate',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ServerCertificate',
      '10': 'panelCertificate'
    },
  ],
};

/// Descriptor for `CertificateAuthority`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List certificateAuthorityDescriptor = $convert.base64Decode(
    'ChRDZXJ0aWZpY2F0ZUF1dGhvcml0eRI9CgVzdGF0ZRgBIAEoDjInLmFkbWluYXhpcy52MS5DZX'
    'J0aWZpY2F0ZUF1dGhvcml0eVN0YXRlUgVzdGF0ZRIWCgZkb21haW4YAiABKAlSBmRvbWFpbhIp'
    'ChBkaXJlY3RvcnlfZG9tYWluGAMgASgJUg9kaXJlY3RvcnlEb21haW4SIgoNcm9vdF9jZXJ0X3'
    'BlbRgEIAEoCVILcm9vdENlcnRQZW0SKQoQcm9vdF9maW5nZXJwcmludBgFIAEoCVIPcm9vdEZp'
    'bmdlcnByaW50EkQKEHJvb3RfZXhwaXJlX3RpbWUYBiABKAsyGi5nb29nbGUucHJvdG9idWYuVG'
    'ltZXN0YW1wUg5yb290RXhwaXJlVGltZRJUChhpbnRlcm1lZGlhdGVfZXhwaXJlX3RpbWUYByAB'
    'KAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUhZpbnRlcm1lZGlhdGVFeHBpcmVUaW1lEi'
    'UKDmluaXRpYWxpemVkX2J5GAggASgJUg1pbml0aWFsaXplZEJ5EkMKD2luaXRpYWxpemVfdGlt'
    'ZRgJIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSDmluaXRpYWxpemVUaW1lEj8KDW'
    'FjdGl2YXRlX3RpbWUYCiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgxhY3RpdmF0'
    'ZVRpbWUSIwoNc2VydmljZV9lcnJvchgLIAEoCVIMc2VydmljZUVycm9yEkwKEXBhbmVsX2Nlcn'
    'RpZmljYXRlGAwgASgLMh8uYWRtaW5heGlzLnYxLlNlcnZlckNlcnRpZmljYXRlUhBwYW5lbENl'
    'cnRpZmljYXRl');

@$core.Deprecated('Use serverCertificateDescriptor instead')
const ServerCertificate$json = {
  '1': 'ServerCertificate',
  '2': [
    {'1': 'dns_names', '3': 1, '4': 3, '5': 9, '10': 'dnsNames'},
    {'1': 'ip_addresses', '3': 2, '4': 3, '5': 9, '10': 'ipAddresses'},
    {
      '1': 'expire_time',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
    {
      '1': 'issued_by_authority',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'issuedByAuthority'
    },
    {'1': 'error', '3': 5, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ServerCertificate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverCertificateDescriptor = $convert.base64Decode(
    'ChFTZXJ2ZXJDZXJ0aWZpY2F0ZRIbCglkbnNfbmFtZXMYASADKAlSCGRuc05hbWVzEiEKDGlwX2'
    'FkZHJlc3NlcxgCIAMoCVILaXBBZGRyZXNzZXMSOwoLZXhwaXJlX3RpbWUYAyABKAsyGi5nb29n'
    'bGUucHJvdG9idWYuVGltZXN0YW1wUgpleHBpcmVUaW1lEi4KE2lzc3VlZF9ieV9hdXRob3JpdH'
    'kYBCABKAhSEWlzc3VlZEJ5QXV0aG9yaXR5EhQKBWVycm9yGAUgASgJUgVlcnJvcg==');

@$core.Deprecated('Use getCertificateAuthorityRequestDescriptor instead')
const GetCertificateAuthorityRequest$json = {
  '1': 'GetCertificateAuthorityRequest',
};

/// Descriptor for `GetCertificateAuthorityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCertificateAuthorityRequestDescriptor =
    $convert.base64Decode('Ch5HZXRDZXJ0aWZpY2F0ZUF1dGhvcml0eVJlcXVlc3Q=');

@$core.Deprecated('Use getCertificateAuthorityResponseDescriptor instead')
const GetCertificateAuthorityResponse$json = {
  '1': 'GetCertificateAuthorityResponse',
  '2': [
    {
      '1': 'authority',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.CertificateAuthority',
      '10': 'authority'
    },
  ],
};

/// Descriptor for `GetCertificateAuthorityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCertificateAuthorityResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRDZXJ0aWZpY2F0ZUF1dGhvcml0eVJlc3BvbnNlEkAKCWF1dGhvcml0eRgBIAEoCzIiLm'
        'FkbWluYXhpcy52MS5DZXJ0aWZpY2F0ZUF1dGhvcml0eVIJYXV0aG9yaXR5');

@$core.Deprecated('Use initializeCertificateAuthorityRequestDescriptor instead')
const InitializeCertificateAuthorityRequest$json = {
  '1': 'InitializeCertificateAuthorityRequest',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'root_key_password', '3': 2, '4': 1, '5': 9, '10': 'rootKeyPassword'},
  ],
};

/// Descriptor for `InitializeCertificateAuthorityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List initializeCertificateAuthorityRequestDescriptor =
    $convert.base64Decode(
        'CiVJbml0aWFsaXplQ2VydGlmaWNhdGVBdXRob3JpdHlSZXF1ZXN0EhYKBmRvbWFpbhgBIAEoCV'
        'IGZG9tYWluEioKEXJvb3Rfa2V5X3Bhc3N3b3JkGAIgASgJUg9yb290S2V5UGFzc3dvcmQ=');

@$core
    .Deprecated('Use initializeCertificateAuthorityResponseDescriptor instead')
const InitializeCertificateAuthorityResponse$json = {
  '1': 'InitializeCertificateAuthorityResponse',
  '2': [
    {
      '1': 'authority',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.CertificateAuthority',
      '10': 'authority'
    },
    {'1': 'root_key_pem', '3': 2, '4': 1, '5': 9, '10': 'rootKeyPem'},
    {
      '1': 'root_key_file_name',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'rootKeyFileName'
    },
  ],
};

/// Descriptor for `InitializeCertificateAuthorityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List initializeCertificateAuthorityResponseDescriptor =
    $convert.base64Decode(
        'CiZJbml0aWFsaXplQ2VydGlmaWNhdGVBdXRob3JpdHlSZXNwb25zZRJACglhdXRob3JpdHkYAS'
        'ABKAsyIi5hZG1pbmF4aXMudjEuQ2VydGlmaWNhdGVBdXRob3JpdHlSCWF1dGhvcml0eRIgCgxy'
        'b290X2tleV9wZW0YAiABKAlSCnJvb3RLZXlQZW0SKwoScm9vdF9rZXlfZmlsZV9uYW1lGAMgAS'
        'gJUg9yb290S2V5RmlsZU5hbWU=');

@$core.Deprecated('Use confirmCertificateAuthorityRequestDescriptor instead')
const ConfirmCertificateAuthorityRequest$json = {
  '1': 'ConfirmCertificateAuthorityRequest',
  '2': [
    {'1': 'root_key_pem', '3': 1, '4': 1, '5': 9, '10': 'rootKeyPem'},
    {'1': 'root_key_password', '3': 2, '4': 1, '5': 9, '10': 'rootKeyPassword'},
  ],
};

/// Descriptor for `ConfirmCertificateAuthorityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmCertificateAuthorityRequestDescriptor =
    $convert.base64Decode(
        'CiJDb25maXJtQ2VydGlmaWNhdGVBdXRob3JpdHlSZXF1ZXN0EiAKDHJvb3Rfa2V5X3BlbRgBIA'
        'EoCVIKcm9vdEtleVBlbRIqChFyb290X2tleV9wYXNzd29yZBgCIAEoCVIPcm9vdEtleVBhc3N3'
        'b3Jk');

@$core.Deprecated('Use confirmCertificateAuthorityResponseDescriptor instead')
const ConfirmCertificateAuthorityResponse$json = {
  '1': 'ConfirmCertificateAuthorityResponse',
  '2': [
    {
      '1': 'authority',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.CertificateAuthority',
      '10': 'authority'
    },
  ],
};

/// Descriptor for `ConfirmCertificateAuthorityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmCertificateAuthorityResponseDescriptor =
    $convert.base64Decode(
        'CiNDb25maXJtQ2VydGlmaWNhdGVBdXRob3JpdHlSZXNwb25zZRJACglhdXRob3JpdHkYASABKA'
        'syIi5hZG1pbmF4aXMudjEuQ2VydGlmaWNhdGVBdXRob3JpdHlSCWF1dGhvcml0eQ==');

@$core.Deprecated('Use cancelCertificateAuthorityRequestDescriptor instead')
const CancelCertificateAuthorityRequest$json = {
  '1': 'CancelCertificateAuthorityRequest',
};

/// Descriptor for `CancelCertificateAuthorityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelCertificateAuthorityRequestDescriptor =
    $convert.base64Decode('CiFDYW5jZWxDZXJ0aWZpY2F0ZUF1dGhvcml0eVJlcXVlc3Q=');

@$core.Deprecated('Use cancelCertificateAuthorityResponseDescriptor instead')
const CancelCertificateAuthorityResponse$json = {
  '1': 'CancelCertificateAuthorityResponse',
  '2': [
    {
      '1': 'authority',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.CertificateAuthority',
      '10': 'authority'
    },
  ],
};

/// Descriptor for `CancelCertificateAuthorityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelCertificateAuthorityResponseDescriptor =
    $convert.base64Decode(
        'CiJDYW5jZWxDZXJ0aWZpY2F0ZUF1dGhvcml0eVJlc3BvbnNlEkAKCWF1dGhvcml0eRgBIAEoCz'
        'IiLmFkbWluYXhpcy52MS5DZXJ0aWZpY2F0ZUF1dGhvcml0eVIJYXV0aG9yaXR5');

const $core.Map<$core.String, $core.dynamic> CertificateServiceBase$json = {
  '1': 'CertificateService',
  '2': [
    {
      '1': 'GetCertificateAuthority',
      '2': '.adminaxis.v1.GetCertificateAuthorityRequest',
      '3': '.adminaxis.v1.GetCertificateAuthorityResponse',
      '4': {'34': 1},
    },
    {
      '1': 'InitializeCertificateAuthority',
      '2': '.adminaxis.v1.InitializeCertificateAuthorityRequest',
      '3': '.adminaxis.v1.InitializeCertificateAuthorityResponse'
    },
    {
      '1': 'ConfirmCertificateAuthority',
      '2': '.adminaxis.v1.ConfirmCertificateAuthorityRequest',
      '3': '.adminaxis.v1.ConfirmCertificateAuthorityResponse'
    },
    {
      '1': 'CancelCertificateAuthority',
      '2': '.adminaxis.v1.CancelCertificateAuthorityRequest',
      '3': '.adminaxis.v1.CancelCertificateAuthorityResponse'
    },
  ],
};

@$core.Deprecated('Use certificateServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    CertificateServiceBase$messageJson = {
  '.adminaxis.v1.GetCertificateAuthorityRequest':
      GetCertificateAuthorityRequest$json,
  '.adminaxis.v1.GetCertificateAuthorityResponse':
      GetCertificateAuthorityResponse$json,
  '.adminaxis.v1.CertificateAuthority': CertificateAuthority$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.ServerCertificate': ServerCertificate$json,
  '.adminaxis.v1.InitializeCertificateAuthorityRequest':
      InitializeCertificateAuthorityRequest$json,
  '.adminaxis.v1.InitializeCertificateAuthorityResponse':
      InitializeCertificateAuthorityResponse$json,
  '.adminaxis.v1.ConfirmCertificateAuthorityRequest':
      ConfirmCertificateAuthorityRequest$json,
  '.adminaxis.v1.ConfirmCertificateAuthorityResponse':
      ConfirmCertificateAuthorityResponse$json,
  '.adminaxis.v1.CancelCertificateAuthorityRequest':
      CancelCertificateAuthorityRequest$json,
  '.adminaxis.v1.CancelCertificateAuthorityResponse':
      CancelCertificateAuthorityResponse$json,
};

/// Descriptor for `CertificateService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List certificateServiceDescriptor = $convert.base64Decode(
    'ChJDZXJ0aWZpY2F0ZVNlcnZpY2USewoXR2V0Q2VydGlmaWNhdGVBdXRob3JpdHkSLC5hZG1pbm'
    'F4aXMudjEuR2V0Q2VydGlmaWNhdGVBdXRob3JpdHlSZXF1ZXN0Gi0uYWRtaW5heGlzLnYxLkdl'
    'dENlcnRpZmljYXRlQXV0aG9yaXR5UmVzcG9uc2UiA5ACARKLAQoeSW5pdGlhbGl6ZUNlcnRpZm'
    'ljYXRlQXV0aG9yaXR5EjMuYWRtaW5heGlzLnYxLkluaXRpYWxpemVDZXJ0aWZpY2F0ZUF1dGhv'
    'cml0eVJlcXVlc3QaNC5hZG1pbmF4aXMudjEuSW5pdGlhbGl6ZUNlcnRpZmljYXRlQXV0aG9yaX'
    'R5UmVzcG9uc2USggEKG0NvbmZpcm1DZXJ0aWZpY2F0ZUF1dGhvcml0eRIwLmFkbWluYXhpcy52'
    'MS5Db25maXJtQ2VydGlmaWNhdGVBdXRob3JpdHlSZXF1ZXN0GjEuYWRtaW5heGlzLnYxLkNvbm'
    'Zpcm1DZXJ0aWZpY2F0ZUF1dGhvcml0eVJlc3BvbnNlEn8KGkNhbmNlbENlcnRpZmljYXRlQXV0'
    'aG9yaXR5Ei8uYWRtaW5heGlzLnYxLkNhbmNlbENlcnRpZmljYXRlQXV0aG9yaXR5UmVxdWVzdB'
    'owLmFkbWluYXhpcy52MS5DYW5jZWxDZXJ0aWZpY2F0ZUF1dGhvcml0eVJlc3BvbnNl');
