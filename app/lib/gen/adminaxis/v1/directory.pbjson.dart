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

@$core.Deprecated('Use loginOrderDescriptor instead')
const LoginOrder$json = {
  '1': 'LoginOrder',
  '2': [
    {'1': 'LOGIN_ORDER_UNSPECIFIED', '2': 0},
    {'1': 'LOGIN_ORDER_GIVEN_NAME_FIRST', '2': 1},
    {'1': 'LOGIN_ORDER_SURNAME_FIRST', '2': 2},
  ],
};

/// Descriptor for `LoginOrder`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List loginOrderDescriptor = $convert.base64Decode(
    'CgpMb2dpbk9yZGVyEhsKF0xPR0lOX09SREVSX1VOU1BFQ0lGSUVEEAASIAocTE9HSU5fT1JERV'
    'JfR0lWRU5fTkFNRV9GSVJTVBABEh0KGUxPR0lOX09SREVSX1NVUk5BTUVfRklSU1QQAg==');

@$core.Deprecated('Use emailSchemeDescriptor instead')
const EmailScheme$json = {
  '1': 'EmailScheme',
  '2': [
    {'1': 'EMAIL_SCHEME_UNSPECIFIED', '2': 0},
    {'1': 'EMAIL_SCHEME_LOGIN_AT_DOMAIN', '2': 1},
  ],
};

/// Descriptor for `EmailScheme`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List emailSchemeDescriptor = $convert.base64Decode(
    'CgtFbWFpbFNjaGVtZRIcChhFTUFJTF9TQ0hFTUVfVU5TUEVDSUZJRUQQABIgChxFTUFJTF9TQ0'
    'hFTUVfTE9HSU5fQVRfRE9NQUlOEAE=');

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
    {
      '1': 'active_directory',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ActiveDirectory',
      '10': 'activeDirectory'
    },
    {
      '1': 'login_pattern',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.LoginPattern',
      '10': 'loginPattern'
    },
    {
      '1': 'email_pattern',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.EmailPattern',
      '10': 'emailPattern'
    },
  ],
};

/// Descriptor for `DirectorySettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directorySettingsDescriptor = $convert.base64Decode(
    'ChFEaXJlY3RvcnlTZXR0aW5ncxIvCgRtb2RlGAEgASgOMhsuYWRtaW5heGlzLnYxLkRpcmVjdG'
    '9yeU1vZGVSBG1vZGUSQQoOY29uZmlndXJlX3RpbWUYAiABKAsyGi5nb29nbGUucHJvdG9idWYu'
    'VGltZXN0YW1wUg1jb25maWd1cmVUaW1lEicKD2F2YWlsYWJsZV9yb2xlcxgDIAMoCVIOYXZhaW'
    'xhYmxlUm9sZXMSSAoQYWN0aXZlX2RpcmVjdG9yeRgEIAEoCzIdLmFkbWluYXhpcy52MS5BY3Rp'
    'dmVEaXJlY3RvcnlSD2FjdGl2ZURpcmVjdG9yeRI/Cg1sb2dpbl9wYXR0ZXJuGAUgASgLMhouYW'
    'RtaW5heGlzLnYxLkxvZ2luUGF0dGVyblIMbG9naW5QYXR0ZXJuEj8KDWVtYWlsX3BhdHRlcm4Y'
    'BiABKAsyGi5hZG1pbmF4aXMudjEuRW1haWxQYXR0ZXJuUgxlbWFpbFBhdHRlcm4=');

@$core.Deprecated('Use getDirectorySettingsRequestDescriptor instead')
const GetDirectorySettingsRequest$json = {
  '1': 'GetDirectorySettingsRequest',
  '2': [
    {'1': 'check_connection', '3': 1, '4': 1, '5': 8, '10': 'checkConnection'},
  ],
};

/// Descriptor for `GetDirectorySettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDirectorySettingsRequestDescriptor =
    $convert.base64Decode(
        'ChtHZXREaXJlY3RvcnlTZXR0aW5nc1JlcXVlc3QSKQoQY2hlY2tfY29ubmVjdGlvbhgBIAEoCF'
        'IPY2hlY2tDb25uZWN0aW9u');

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
    {
      '1': 'check',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.DirectoryCheck',
      '10': 'check'
    },
  ],
};

/// Descriptor for `GetDirectorySettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDirectorySettingsResponseDescriptor =
    $convert.base64Decode(
        'ChxHZXREaXJlY3RvcnlTZXR0aW5nc1Jlc3BvbnNlEjsKCHNldHRpbmdzGAEgASgLMh8uYWRtaW'
        '5heGlzLnYxLkRpcmVjdG9yeVNldHRpbmdzUghzZXR0aW5ncxIyCgVjaGVjaxgCIAEoCzIcLmFk'
        'bWluYXhpcy52MS5EaXJlY3RvcnlDaGVja1IFY2hlY2s=');

@$core.Deprecated('Use directoryCheckDescriptor instead')
const DirectoryCheck$json = {
  '1': 'DirectoryCheck',
  '2': [
    {'1': 'error', '3': 1, '4': 1, '5': 9, '10': 'error'},
    {'1': 'user_count', '3': 2, '4': 1, '5': 5, '10': 'userCount'},
    {'1': 'role_groups', '3': 3, '4': 3, '5': 9, '10': 'roleGroups'},
    {'1': 'writable', '3': 4, '4': 1, '5': 8, '10': 'writable'},
    {
      '1': 'last_contact_time',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastContactTime'
    },
  ],
};

/// Descriptor for `DirectoryCheck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directoryCheckDescriptor = $convert.base64Decode(
    'Cg5EaXJlY3RvcnlDaGVjaxIUCgVlcnJvchgBIAEoCVIFZXJyb3ISHQoKdXNlcl9jb3VudBgCIA'
    'EoBVIJdXNlckNvdW50Eh8KC3JvbGVfZ3JvdXBzGAMgAygJUgpyb2xlR3JvdXBzEhoKCHdyaXRh'
    'YmxlGAQgASgIUgh3cml0YWJsZRJGChFsYXN0X2NvbnRhY3RfdGltZRgFIAEoCzIaLmdvb2dsZS'
    '5wcm90b2J1Zi5UaW1lc3RhbXBSD2xhc3RDb250YWN0VGltZQ==');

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
    {
      '1': 'active_directory',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ActiveDirectory',
      '9': 0,
      '10': 'activeDirectory'
    },
    {'1': 'validate_only', '3': 3, '4': 1, '5': 8, '10': 'validateOnly'},
  ],
  '8': [
    {'1': 'source'},
  ],
};

/// Descriptor for `ConfigureDirectoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configureDirectoryRequestDescriptor = $convert.base64Decode(
    'ChlDb25maWd1cmVEaXJlY3RvcnlSZXF1ZXN0Ej0KCGludGVybmFsGAEgASgLMh8uYWRtaW5heG'
    'lzLnYxLkludGVybmFsRGlyZWN0b3J5SABSCGludGVybmFsEkoKEGFjdGl2ZV9kaXJlY3RvcnkY'
    'AiABKAsyHS5hZG1pbmF4aXMudjEuQWN0aXZlRGlyZWN0b3J5SABSD2FjdGl2ZURpcmVjdG9yeR'
    'IjCg12YWxpZGF0ZV9vbmx5GAMgASgIUgx2YWxpZGF0ZU9ubHlCCAoGc291cmNl');

@$core.Deprecated('Use internalDirectoryDescriptor instead')
const InternalDirectory$json = {
  '1': 'InternalDirectory',
};

/// Descriptor for `InternalDirectory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List internalDirectoryDescriptor =
    $convert.base64Decode('ChFJbnRlcm5hbERpcmVjdG9yeQ==');

@$core.Deprecated('Use activeDirectoryDescriptor instead')
const ActiveDirectory$json = {
  '1': 'ActiveDirectory',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
    {'1': 'server_name', '3': 2, '4': 1, '5': 9, '10': 'serverName'},
    {'1': 'base_dn', '3': 3, '4': 1, '5': 9, '10': 'baseDn'},
    {'1': 'bind_user', '3': 4, '4': 1, '5': 9, '10': 'bindUser'},
    {'1': 'bind_password', '3': 5, '4': 1, '5': 9, '10': 'bindPassword'},
    {'1': 'ca_cert_pem', '3': 6, '4': 1, '5': 9, '10': 'caCertPem'},
    {'1': 'plain_ldap', '3': 7, '4': 1, '5': 8, '10': 'plainLdap'},
  ],
};

/// Descriptor for `ActiveDirectory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List activeDirectoryDescriptor = $convert.base64Decode(
    'Cg9BY3RpdmVEaXJlY3RvcnkSGAoHYWRkcmVzcxgBIAEoCVIHYWRkcmVzcxIfCgtzZXJ2ZXJfbm'
    'FtZRgCIAEoCVIKc2VydmVyTmFtZRIXCgdiYXNlX2RuGAMgASgJUgZiYXNlRG4SGwoJYmluZF91'
    'c2VyGAQgASgJUghiaW5kVXNlchIjCg1iaW5kX3Bhc3N3b3JkGAUgASgJUgxiaW5kUGFzc3dvcm'
    'QSHgoLY2FfY2VydF9wZW0YBiABKAlSCWNhQ2VydFBlbRIdCgpwbGFpbl9sZGFwGAcgASgIUglw'
    'bGFpbkxkYXA=');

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
    {
      '1': 'check',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.DirectoryCheck',
      '10': 'check'
    },
  ],
};

/// Descriptor for `ConfigureDirectoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configureDirectoryResponseDescriptor =
    $convert.base64Decode(
        'ChpDb25maWd1cmVEaXJlY3RvcnlSZXNwb25zZRI7CghzZXR0aW5ncxgBIAEoCzIfLmFkbWluYX'
        'hpcy52MS5EaXJlY3RvcnlTZXR0aW5nc1IIc2V0dGluZ3MSMgoFY2hlY2sYAiABKAsyHC5hZG1p'
        'bmF4aXMudjEuRGlyZWN0b3J5Q2hlY2tSBWNoZWNr');

@$core.Deprecated('Use loginPatternDescriptor instead')
const LoginPattern$json = {
  '1': 'LoginPattern',
  '2': [
    {
      '1': 'order',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.LoginOrder',
      '10': 'order'
    },
    {
      '1': 'given_name_letters',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'givenNameLetters'
    },
    {'1': 'surname_letters', '3': 3, '4': 1, '5': 5, '10': 'surnameLetters'},
    {'1': 'separator', '3': 4, '4': 1, '5': 9, '10': 'separator'},
    {'1': 'number_digits', '3': 5, '4': 1, '5': 5, '10': 'numberDigits'},
    {'1': 'first_number', '3': 6, '4': 1, '5': 5, '10': 'firstNumber'},
    {'1': 'extend_given_name', '3': 7, '4': 1, '5': 8, '10': 'extendGivenName'},
  ],
};

/// Descriptor for `LoginPattern`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginPatternDescriptor = $convert.base64Decode(
    'CgxMb2dpblBhdHRlcm4SLgoFb3JkZXIYASABKA4yGC5hZG1pbmF4aXMudjEuTG9naW5PcmRlcl'
    'IFb3JkZXISLAoSZ2l2ZW5fbmFtZV9sZXR0ZXJzGAIgASgFUhBnaXZlbk5hbWVMZXR0ZXJzEicK'
    'D3N1cm5hbWVfbGV0dGVycxgDIAEoBVIOc3VybmFtZUxldHRlcnMSHAoJc2VwYXJhdG9yGAQgAS'
    'gJUglzZXBhcmF0b3ISIwoNbnVtYmVyX2RpZ2l0cxgFIAEoBVIMbnVtYmVyRGlnaXRzEiEKDGZp'
    'cnN0X251bWJlchgGIAEoBVILZmlyc3ROdW1iZXISKgoRZXh0ZW5kX2dpdmVuX25hbWUYByABKA'
    'hSD2V4dGVuZEdpdmVuTmFtZQ==');

@$core.Deprecated('Use loginExampleDescriptor instead')
const LoginExample$json = {
  '1': 'LoginExample',
  '2': [
    {'1': 'given_name', '3': 1, '4': 1, '5': 9, '10': 'givenName'},
    {'1': 'surname', '3': 2, '4': 1, '5': 9, '10': 'surname'},
    {'1': 'usernames', '3': 3, '4': 3, '5': 9, '10': 'usernames'},
  ],
};

/// Descriptor for `LoginExample`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginExampleDescriptor = $convert.base64Decode(
    'CgxMb2dpbkV4YW1wbGUSHQoKZ2l2ZW5fbmFtZRgBIAEoCVIJZ2l2ZW5OYW1lEhgKB3N1cm5hbW'
    'UYAiABKAlSB3N1cm5hbWUSHAoJdXNlcm5hbWVzGAMgAygJUgl1c2VybmFtZXM=');

@$core.Deprecated('Use updateLoginPatternRequestDescriptor instead')
const UpdateLoginPatternRequest$json = {
  '1': 'UpdateLoginPatternRequest',
  '2': [
    {
      '1': 'login_pattern',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.LoginPattern',
      '10': 'loginPattern'
    },
    {'1': 'validate_only', '3': 2, '4': 1, '5': 8, '10': 'validateOnly'},
  ],
};

/// Descriptor for `UpdateLoginPatternRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateLoginPatternRequestDescriptor = $convert.base64Decode(
    'ChlVcGRhdGVMb2dpblBhdHRlcm5SZXF1ZXN0Ej8KDWxvZ2luX3BhdHRlcm4YASABKAsyGi5hZG'
    '1pbmF4aXMudjEuTG9naW5QYXR0ZXJuUgxsb2dpblBhdHRlcm4SIwoNdmFsaWRhdGVfb25seRgC'
    'IAEoCFIMdmFsaWRhdGVPbmx5');

@$core.Deprecated('Use updateLoginPatternResponseDescriptor instead')
const UpdateLoginPatternResponse$json = {
  '1': 'UpdateLoginPatternResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.DirectorySettings',
      '10': 'settings'
    },
    {
      '1': 'examples',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.LoginExample',
      '10': 'examples'
    },
  ],
};

/// Descriptor for `UpdateLoginPatternResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateLoginPatternResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVMb2dpblBhdHRlcm5SZXNwb25zZRI7CghzZXR0aW5ncxgBIAEoCzIfLmFkbWluYX'
        'hpcy52MS5EaXJlY3RvcnlTZXR0aW5nc1IIc2V0dGluZ3MSNgoIZXhhbXBsZXMYAiADKAsyGi5h'
        'ZG1pbmF4aXMudjEuTG9naW5FeGFtcGxlUghleGFtcGxlcw==');

@$core.Deprecated('Use emailPatternDescriptor instead')
const EmailPattern$json = {
  '1': 'EmailPattern',
  '2': [
    {
      '1': 'scheme',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.EmailScheme',
      '10': 'scheme'
    },
    {'1': 'domain', '3': 2, '4': 1, '5': 9, '10': 'domain'},
  ],
};

/// Descriptor for `EmailPattern`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List emailPatternDescriptor = $convert.base64Decode(
    'CgxFbWFpbFBhdHRlcm4SMQoGc2NoZW1lGAEgASgOMhkuYWRtaW5heGlzLnYxLkVtYWlsU2NoZW'
    '1lUgZzY2hlbWUSFgoGZG9tYWluGAIgASgJUgZkb21haW4=');

@$core.Deprecated('Use updateEmailPatternRequestDescriptor instead')
const UpdateEmailPatternRequest$json = {
  '1': 'UpdateEmailPatternRequest',
  '2': [
    {
      '1': 'email_pattern',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.EmailPattern',
      '10': 'emailPattern'
    },
  ],
};

/// Descriptor for `UpdateEmailPatternRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateEmailPatternRequestDescriptor =
    $convert.base64Decode(
        'ChlVcGRhdGVFbWFpbFBhdHRlcm5SZXF1ZXN0Ej8KDWVtYWlsX3BhdHRlcm4YASABKAsyGi5hZG'
        '1pbmF4aXMudjEuRW1haWxQYXR0ZXJuUgxlbWFpbFBhdHRlcm4=');

@$core.Deprecated('Use updateEmailPatternResponseDescriptor instead')
const UpdateEmailPatternResponse$json = {
  '1': 'UpdateEmailPatternResponse',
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

/// Descriptor for `UpdateEmailPatternResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateEmailPatternResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVFbWFpbFBhdHRlcm5SZXNwb25zZRI7CghzZXR0aW5ncxgBIAEoCzIfLmFkbWluYX'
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
    {
      '1': 'UpdateLoginPattern',
      '2': '.adminaxis.v1.UpdateLoginPatternRequest',
      '3': '.adminaxis.v1.UpdateLoginPatternResponse'
    },
    {
      '1': 'UpdateEmailPattern',
      '2': '.adminaxis.v1.UpdateEmailPatternRequest',
      '3': '.adminaxis.v1.UpdateEmailPatternResponse'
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
  '.adminaxis.v1.ActiveDirectory': ActiveDirectory$json,
  '.adminaxis.v1.LoginPattern': LoginPattern$json,
  '.adminaxis.v1.EmailPattern': EmailPattern$json,
  '.adminaxis.v1.DirectoryCheck': DirectoryCheck$json,
  '.adminaxis.v1.ConfigureDirectoryRequest': ConfigureDirectoryRequest$json,
  '.adminaxis.v1.InternalDirectory': InternalDirectory$json,
  '.adminaxis.v1.ConfigureDirectoryResponse': ConfigureDirectoryResponse$json,
  '.adminaxis.v1.UpdateLoginPatternRequest': UpdateLoginPatternRequest$json,
  '.adminaxis.v1.UpdateLoginPatternResponse': UpdateLoginPatternResponse$json,
  '.adminaxis.v1.LoginExample': LoginExample$json,
  '.adminaxis.v1.UpdateEmailPatternRequest': UpdateEmailPatternRequest$json,
  '.adminaxis.v1.UpdateEmailPatternResponse': UpdateEmailPatternResponse$json,
};

/// Descriptor for `DirectoryService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List directoryServiceDescriptor = $convert.base64Decode(
    'ChBEaXJlY3RvcnlTZXJ2aWNlEnIKFEdldERpcmVjdG9yeVNldHRpbmdzEikuYWRtaW5heGlzLn'
    'YxLkdldERpcmVjdG9yeVNldHRpbmdzUmVxdWVzdBoqLmFkbWluYXhpcy52MS5HZXREaXJlY3Rv'
    'cnlTZXR0aW5nc1Jlc3BvbnNlIgOQAgESZwoSQ29uZmlndXJlRGlyZWN0b3J5EicuYWRtaW5heG'
    'lzLnYxLkNvbmZpZ3VyZURpcmVjdG9yeVJlcXVlc3QaKC5hZG1pbmF4aXMudjEuQ29uZmlndXJl'
    'RGlyZWN0b3J5UmVzcG9uc2USZwoSVXBkYXRlTG9naW5QYXR0ZXJuEicuYWRtaW5heGlzLnYxLl'
    'VwZGF0ZUxvZ2luUGF0dGVyblJlcXVlc3QaKC5hZG1pbmF4aXMudjEuVXBkYXRlTG9naW5QYXR0'
    'ZXJuUmVzcG9uc2USZwoSVXBkYXRlRW1haWxQYXR0ZXJuEicuYWRtaW5heGlzLnYxLlVwZGF0ZU'
    'VtYWlsUGF0dGVyblJlcXVlc3QaKC5hZG1pbmF4aXMudjEuVXBkYXRlRW1haWxQYXR0ZXJuUmVz'
    'cG9uc2U=');
