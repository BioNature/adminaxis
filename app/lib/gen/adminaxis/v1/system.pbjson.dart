// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/system.proto.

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

@$core.Deprecated('Use serviceDescriptor instead')
const Service$json = {
  '1': 'Service',
  '2': [
    {'1': 'SERVICE_UNSPECIFIED', '2': 0},
    {'1': 'SERVICE_DIRECTORY', '2': 1},
    {'1': 'SERVICE_DATABASE', '2': 2},
  ],
};

/// Descriptor for `Service`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List serviceDescriptor = $convert.base64Decode(
    'CgdTZXJ2aWNlEhcKE1NFUlZJQ0VfVU5TUEVDSUZJRUQQABIVChFTRVJWSUNFX0RJUkVDVE9SWR'
    'ABEhQKEFNFUlZJQ0VfREFUQUJBU0UQAg==');

@$core.Deprecated('Use getServiceStatusRequestDescriptor instead')
const GetServiceStatusRequest$json = {
  '1': 'GetServiceStatusRequest',
  '2': [
    {
      '1': 'service',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.Service',
      '10': 'service'
    },
  ],
};

/// Descriptor for `GetServiceStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getServiceStatusRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRTZXJ2aWNlU3RhdHVzUmVxdWVzdBIvCgdzZXJ2aWNlGAEgASgOMhUuYWRtaW5heGlzLn'
        'YxLlNlcnZpY2VSB3NlcnZpY2U=');

@$core.Deprecated('Use getServiceStatusResponseDescriptor instead')
const GetServiceStatusResponse$json = {
  '1': 'GetServiceStatusResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ServiceStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `GetServiceStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getServiceStatusResponseDescriptor =
    $convert.base64Decode(
        'ChhHZXRTZXJ2aWNlU3RhdHVzUmVzcG9uc2USMwoGc3RhdHVzGAEgASgLMhsuYWRtaW5heGlzLn'
        'YxLlNlcnZpY2VTdGF0dXNSBnN0YXR1cw==');

@$core.Deprecated('Use serviceStatusDescriptor instead')
const ServiceStatus$json = {
  '1': 'ServiceStatus',
  '2': [
    {
      '1': 'service',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.Service',
      '10': 'service'
    },
    {'1': 'deployed', '3': 2, '4': 1, '5': 8, '10': 'deployed'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'user', '3': 4, '4': 1, '5': 9, '10': 'user'},
    {'1': 'address', '3': 5, '4': 1, '5': 9, '10': 'address'},
    {'1': 'server_name', '3': 6, '4': 1, '5': 9, '10': 'serverName'},
    {'1': 'image', '3': 7, '4': 1, '5': 9, '10': 'image'},
    {'1': 'kubernetes', '3': 8, '4': 1, '5': 9, '10': 'kubernetes'},
    {
      '1': 'checks',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.ServiceCheck',
      '10': 'checks'
    },
    {'1': 'error', '3': 10, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `ServiceStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serviceStatusDescriptor = $convert.base64Decode(
    'Cg1TZXJ2aWNlU3RhdHVzEi8KB3NlcnZpY2UYASABKA4yFS5hZG1pbmF4aXMudjEuU2VydmljZV'
    'IHc2VydmljZRIaCghkZXBsb3llZBgCIAEoCFIIZGVwbG95ZWQSEgoEbmFtZRgDIAEoCVIEbmFt'
    'ZRISCgR1c2VyGAQgASgJUgR1c2VyEhgKB2FkZHJlc3MYBSABKAlSB2FkZHJlc3MSHwoLc2Vydm'
    'VyX25hbWUYBiABKAlSCnNlcnZlck5hbWUSFAoFaW1hZ2UYByABKAlSBWltYWdlEh4KCmt1YmVy'
    'bmV0ZXMYCCABKAlSCmt1YmVybmV0ZXMSMgoGY2hlY2tzGAkgAygLMhouYWRtaW5heGlzLnYxLl'
    'NlcnZpY2VDaGVja1IGY2hlY2tzEhQKBWVycm9yGAogASgJUgVlcnJvcg==');

@$core.Deprecated('Use serviceCheckDescriptor instead')
const ServiceCheck$json = {
  '1': 'ServiceCheck',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'ok', '3': 2, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'error', '3': 3, '4': 1, '5': 9, '10': 'error'},
    {'1': 'count', '3': 4, '4': 1, '5': 3, '10': 'count'},
    {'1': 'detail', '3': 5, '4': 1, '5': 9, '10': 'detail'},
  ],
};

/// Descriptor for `ServiceCheck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serviceCheckDescriptor = $convert.base64Decode(
    'CgxTZXJ2aWNlQ2hlY2sSDgoCaWQYASABKAlSAmlkEg4KAm9rGAIgASgIUgJvaxIUCgVlcnJvch'
    'gDIAEoCVIFZXJyb3ISFAoFY291bnQYBCABKANSBWNvdW50EhYKBmRldGFpbBgFIAEoCVIGZGV0'
    'YWls');

@$core.Deprecated('Use getServiceLogsRequestDescriptor instead')
const GetServiceLogsRequest$json = {
  '1': 'GetServiceLogsRequest',
  '2': [
    {
      '1': 'service',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.Service',
      '10': 'service'
    },
    {'1': 'tail', '3': 2, '4': 1, '5': 5, '10': 'tail'},
  ],
};

/// Descriptor for `GetServiceLogsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getServiceLogsRequestDescriptor = $convert.base64Decode(
    'ChVHZXRTZXJ2aWNlTG9nc1JlcXVlc3QSLwoHc2VydmljZRgBIAEoDjIVLmFkbWluYXhpcy52MS'
    '5TZXJ2aWNlUgdzZXJ2aWNlEhIKBHRhaWwYAiABKAVSBHRhaWw=');

@$core.Deprecated('Use getServiceLogsResponseDescriptor instead')
const GetServiceLogsResponse$json = {
  '1': 'GetServiceLogsResponse',
  '2': [
    {'1': 'lines', '3': 1, '4': 3, '5': 9, '10': 'lines'},
  ],
};

/// Descriptor for `GetServiceLogsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getServiceLogsResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRTZXJ2aWNlTG9nc1Jlc3BvbnNlEhQKBWxpbmVzGAEgAygJUgVsaW5lcw==');

const $core.Map<$core.String, $core.dynamic> SystemServiceBase$json = {
  '1': 'SystemService',
  '2': [
    {
      '1': 'GetServiceStatus',
      '2': '.adminaxis.v1.GetServiceStatusRequest',
      '3': '.adminaxis.v1.GetServiceStatusResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetServiceLogs',
      '2': '.adminaxis.v1.GetServiceLogsRequest',
      '3': '.adminaxis.v1.GetServiceLogsResponse',
      '4': {'34': 1},
    },
  ],
};

@$core.Deprecated('Use systemServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    SystemServiceBase$messageJson = {
  '.adminaxis.v1.GetServiceStatusRequest': GetServiceStatusRequest$json,
  '.adminaxis.v1.GetServiceStatusResponse': GetServiceStatusResponse$json,
  '.adminaxis.v1.ServiceStatus': ServiceStatus$json,
  '.adminaxis.v1.ServiceCheck': ServiceCheck$json,
  '.adminaxis.v1.GetServiceLogsRequest': GetServiceLogsRequest$json,
  '.adminaxis.v1.GetServiceLogsResponse': GetServiceLogsResponse$json,
};

/// Descriptor for `SystemService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List systemServiceDescriptor = $convert.base64Decode(
    'Cg1TeXN0ZW1TZXJ2aWNlEmYKEEdldFNlcnZpY2VTdGF0dXMSJS5hZG1pbmF4aXMudjEuR2V0U2'
    'VydmljZVN0YXR1c1JlcXVlc3QaJi5hZG1pbmF4aXMudjEuR2V0U2VydmljZVN0YXR1c1Jlc3Bv'
    'bnNlIgOQAgESYAoOR2V0U2VydmljZUxvZ3MSIy5hZG1pbmF4aXMudjEuR2V0U2VydmljZUxvZ3'
    'NSZXF1ZXN0GiQuYWRtaW5heGlzLnYxLkdldFNlcnZpY2VMb2dzUmVzcG9uc2UiA5ACAQ==');
