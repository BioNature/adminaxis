// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/directory.proto.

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

@$core.Deprecated('Use directoryModeDescriptor instead')
const DirectoryMode$json = {
  '1': 'DirectoryMode',
  '2': [
    {'1': 'DIRECTORY_MODE_UNSPECIFIED', '2': 0},
    {'1': 'DIRECTORY_MODE_INTERNAL', '2': 1},
    {'1': 'DIRECTORY_MODE_ACTIVE_DIRECTORY', '2': 2},
    {'1': 'DIRECTORY_MODE_EXTERNAL_LDAP', '2': 3},
  ],
};

/// Descriptor for `DirectoryMode`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List directoryModeDescriptor = $convert.base64Decode(
    'Cg1EaXJlY3RvcnlNb2RlEh4KGkRJUkVDVE9SWV9NT0RFX1VOU1BFQ0lGSUVEEAASGwoXRElSRU'
    'NUT1JZX01PREVfSU5URVJOQUwQARIjCh9ESVJFQ1RPUllfTU9ERV9BQ1RJVkVfRElSRUNUT1JZ'
    'EAISIAocRElSRUNUT1JZX01PREVfRVhURVJOQUxfTERBUBAD');

@$core.Deprecated('Use directorySettingsDescriptor instead')
const DirectorySettings$json = {
  '1': 'DirectorySettings',
  '2': [
    {
      '1': 'mode',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.DirectoryMode',
      '10': 'mode'
    },
    {
      '1': 'configure_time',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'configureTime'
    },
    {'1': 'available_roles', '3': 3, '4': 3, '5': 9, '10': 'availableRoles'},
  ],
};

/// Descriptor for `DirectorySettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directorySettingsDescriptor = $convert.base64Decode(
    'ChFEaXJlY3RvcnlTZXR0aW5ncxIvCgRtb2RlGAEgASgOMhsuYWRtaW5heGlzLnYxLkRpcmVjdG'
    '9yeU1vZGVSBG1vZGUSQQoOY29uZmlndXJlX3RpbWUYAiABKAsyGi5nb29nbGUucHJvdG9idWYu'
    'VGltZXN0YW1wUg1jb25maWd1cmVUaW1lEicKD2F2YWlsYWJsZV9yb2xlcxgDIAMoCVIOYXZhaW'
    'xhYmxlUm9sZXM=');

@$core.Deprecated('Use getDirectorySettingsRequestDescriptor instead')
const GetDirectorySettingsRequest$json = {
  '1': 'GetDirectorySettingsRequest',
};

/// Descriptor for `GetDirectorySettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDirectorySettingsRequestDescriptor =
    $convert.base64Decode('ChtHZXREaXJlY3RvcnlTZXR0aW5nc1JlcXVlc3Q=');

@$core.Deprecated('Use getDirectorySettingsResponseDescriptor instead')
const GetDirectorySettingsResponse$json = {
  '1': 'GetDirectorySettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.DirectorySettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `GetDirectorySettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDirectorySettingsResponseDescriptor =
    $convert.base64Decode(
        'ChxHZXREaXJlY3RvcnlTZXR0aW5nc1Jlc3BvbnNlEjsKCHNldHRpbmdzGAEgASgLMh8uYWRtaW'
        '5heGlzLnYxLkRpcmVjdG9yeVNldHRpbmdzUghzZXR0aW5ncw==');

@$core.Deprecated('Use configureDirectoryRequestDescriptor instead')
const ConfigureDirectoryRequest$json = {
  '1': 'ConfigureDirectoryRequest',
  '2': [
    {
      '1': 'internal',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.InternalDirectory',
      '9': 0,
      '10': 'internal'
    },
  ],
  '8': [
    {'1': 'source'},
  ],
};

/// Descriptor for `ConfigureDirectoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configureDirectoryRequestDescriptor =
    $convert.base64Decode(
        'ChlDb25maWd1cmVEaXJlY3RvcnlSZXF1ZXN0Ej0KCGludGVybmFsGAEgASgLMh8uYWRtaW5heG'
        'lzLnYxLkludGVybmFsRGlyZWN0b3J5SABSCGludGVybmFsQggKBnNvdXJjZQ==');

@$core.Deprecated('Use internalDirectoryDescriptor instead')
const InternalDirectory$json = {
  '1': 'InternalDirectory',
};

/// Descriptor for `InternalDirectory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List internalDirectoryDescriptor =
    $convert.base64Decode('ChFJbnRlcm5hbERpcmVjdG9yeQ==');

@$core.Deprecated('Use configureDirectoryResponseDescriptor instead')
const ConfigureDirectoryResponse$json = {
  '1': 'ConfigureDirectoryResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.DirectorySettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `ConfigureDirectoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configureDirectoryResponseDescriptor =
    $convert.base64Decode(
        'ChpDb25maWd1cmVEaXJlY3RvcnlSZXNwb25zZRI7CghzZXR0aW5ncxgBIAEoCzIfLmFkbWluYX'
        'hpcy52MS5EaXJlY3RvcnlTZXR0aW5nc1IIc2V0dGluZ3M=');

const $core.Map<$core.String, $core.dynamic> DirectoryServiceBase$json = {
  '1': 'DirectoryService',
  '2': [
    {
      '1': 'GetDirectorySettings',
      '2': '.adminaxis.v1.GetDirectorySettingsRequest',
      '3': '.adminaxis.v1.GetDirectorySettingsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ConfigureDirectory',
      '2': '.adminaxis.v1.ConfigureDirectoryRequest',
      '3': '.adminaxis.v1.ConfigureDirectoryResponse'
    },
  ],
};

@$core.Deprecated('Use directoryServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DirectoryServiceBase$messageJson = {
  '.adminaxis.v1.GetDirectorySettingsRequest': GetDirectorySettingsRequest$json,
  '.adminaxis.v1.GetDirectorySettingsResponse':
      GetDirectorySettingsResponse$json,
  '.adminaxis.v1.DirectorySettings': DirectorySettings$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.ConfigureDirectoryRequest': ConfigureDirectoryRequest$json,
  '.adminaxis.v1.InternalDirectory': InternalDirectory$json,
  '.adminaxis.v1.ConfigureDirectoryResponse': ConfigureDirectoryResponse$json,
};

/// Descriptor for `DirectoryService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List directoryServiceDescriptor = $convert.base64Decode(
    'ChBEaXJlY3RvcnlTZXJ2aWNlEnIKFEdldERpcmVjdG9yeVNldHRpbmdzEikuYWRtaW5heGlzLn'
    'YxLkdldERpcmVjdG9yeVNldHRpbmdzUmVxdWVzdBoqLmFkbWluYXhpcy52MS5HZXREaXJlY3Rv'
    'cnlTZXR0aW5nc1Jlc3BvbnNlIgOQAgESZwoSQ29uZmlndXJlRGlyZWN0b3J5EicuYWRtaW5heG'
    'lzLnYxLkNvbmZpZ3VyZURpcmVjdG9yeVJlcXVlc3QaKC5hZG1pbmF4aXMudjEuQ29uZmlndXJl'
    'RGlyZWN0b3J5UmVzcG9uc2U=');
