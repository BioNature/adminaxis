// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/mail.proto.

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

@$core.Deprecated('Use mailSecurityDescriptor instead')
const MailSecurity$json = {
  '1': 'MailSecurity',
  '2': [
    {'1': 'MAIL_SECURITY_UNSPECIFIED', '2': 0},
    {'1': 'MAIL_SECURITY_STARTTLS', '2': 1},
    {'1': 'MAIL_SECURITY_TLS', '2': 2},
    {'1': 'MAIL_SECURITY_NONE', '2': 3},
  ],
};

/// Descriptor for `MailSecurity`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List mailSecurityDescriptor = $convert.base64Decode(
    'CgxNYWlsU2VjdXJpdHkSHQoZTUFJTF9TRUNVUklUWV9VTlNQRUNJRklFRBAAEhoKFk1BSUxfU0'
    'VDVVJJVFlfU1RBUlRUTFMQARIVChFNQUlMX1NFQ1VSSVRZX1RMUxACEhYKEk1BSUxfU0VDVVJJ'
    'VFlfTk9ORRAD');

@$core.Deprecated('Use mailSettingsDescriptor instead')
const MailSettings$json = {
  '1': 'MailSettings',
  '2': [
    {'1': 'host', '3': 1, '4': 1, '5': 9, '10': 'host'},
    {'1': 'port', '3': 2, '4': 1, '5': 5, '10': 'port'},
    {
      '1': 'security',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.MailSecurity',
      '10': 'security'
    },
    {'1': 'username', '3': 4, '4': 1, '5': 9, '10': 'username'},
    {'1': 'password_set', '3': 5, '4': 1, '5': 8, '10': 'passwordSet'},
    {'1': 'from_address', '3': 6, '4': 1, '5': 9, '10': 'fromAddress'},
    {'1': 'from_name', '3': 7, '4': 1, '5': 9, '10': 'fromName'},
    {'1': 'panel_url', '3': 8, '4': 1, '5': 9, '10': 'panelUrl'},
    {'1': 'configured_by', '3': 9, '4': 1, '5': 9, '10': 'configuredBy'},
    {
      '1': 'configure_time',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'configureTime'
    },
  ],
};

/// Descriptor for `MailSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mailSettingsDescriptor = $convert.base64Decode(
    'CgxNYWlsU2V0dGluZ3MSEgoEaG9zdBgBIAEoCVIEaG9zdBISCgRwb3J0GAIgASgFUgRwb3J0Ej'
    'YKCHNlY3VyaXR5GAMgASgOMhouYWRtaW5heGlzLnYxLk1haWxTZWN1cml0eVIIc2VjdXJpdHkS'
    'GgoIdXNlcm5hbWUYBCABKAlSCHVzZXJuYW1lEiEKDHBhc3N3b3JkX3NldBgFIAEoCFILcGFzc3'
    'dvcmRTZXQSIQoMZnJvbV9hZGRyZXNzGAYgASgJUgtmcm9tQWRkcmVzcxIbCglmcm9tX25hbWUY'
    'ByABKAlSCGZyb21OYW1lEhsKCXBhbmVsX3VybBgIIAEoCVIIcGFuZWxVcmwSIwoNY29uZmlndX'
    'JlZF9ieRgJIAEoCVIMY29uZmlndXJlZEJ5EkEKDmNvbmZpZ3VyZV90aW1lGAogASgLMhouZ29v'
    'Z2xlLnByb3RvYnVmLlRpbWVzdGFtcFINY29uZmlndXJlVGltZQ==');

@$core.Deprecated('Use getMailSettingsRequestDescriptor instead')
const GetMailSettingsRequest$json = {
  '1': 'GetMailSettingsRequest',
};

/// Descriptor for `GetMailSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMailSettingsRequestDescriptor =
    $convert.base64Decode('ChZHZXRNYWlsU2V0dGluZ3NSZXF1ZXN0');

@$core.Deprecated('Use getMailSettingsResponseDescriptor instead')
const GetMailSettingsResponse$json = {
  '1': 'GetMailSettingsResponse',
  '2': [
    {'1': 'configured', '3': 1, '4': 1, '5': 8, '10': 'configured'},
    {
      '1': 'settings',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.MailSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `GetMailSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMailSettingsResponseDescriptor = $convert.base64Decode(
    'ChdHZXRNYWlsU2V0dGluZ3NSZXNwb25zZRIeCgpjb25maWd1cmVkGAEgASgIUgpjb25maWd1cm'
    'VkEjYKCHNldHRpbmdzGAIgASgLMhouYWRtaW5heGlzLnYxLk1haWxTZXR0aW5nc1IIc2V0dGlu'
    'Z3M=');

@$core.Deprecated('Use updateMailSettingsRequestDescriptor instead')
const UpdateMailSettingsRequest$json = {
  '1': 'UpdateMailSettingsRequest',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.MailSettings',
      '10': 'settings'
    },
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'keep_password', '3': 3, '4': 1, '5': 8, '10': 'keepPassword'},
  ],
};

/// Descriptor for `UpdateMailSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMailSettingsRequestDescriptor = $convert.base64Decode(
    'ChlVcGRhdGVNYWlsU2V0dGluZ3NSZXF1ZXN0EjYKCHNldHRpbmdzGAEgASgLMhouYWRtaW5heG'
    'lzLnYxLk1haWxTZXR0aW5nc1IIc2V0dGluZ3MSGgoIcGFzc3dvcmQYAiABKAlSCHBhc3N3b3Jk'
    'EiMKDWtlZXBfcGFzc3dvcmQYAyABKAhSDGtlZXBQYXNzd29yZA==');

@$core.Deprecated('Use updateMailSettingsResponseDescriptor instead')
const UpdateMailSettingsResponse$json = {
  '1': 'UpdateMailSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.MailSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateMailSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMailSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVNYWlsU2V0dGluZ3NSZXNwb25zZRI2CghzZXR0aW5ncxgBIAEoCzIaLmFkbWluYX'
        'hpcy52MS5NYWlsU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use sendTestMailRequestDescriptor instead')
const SendTestMailRequest$json = {
  '1': 'SendTestMailRequest',
  '2': [
    {'1': 'to', '3': 1, '4': 1, '5': 9, '10': 'to'},
  ],
};

/// Descriptor for `SendTestMailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendTestMailRequestDescriptor = $convert
    .base64Decode('ChNTZW5kVGVzdE1haWxSZXF1ZXN0Eg4KAnRvGAEgASgJUgJ0bw==');

@$core.Deprecated('Use sendTestMailResponseDescriptor instead')
const SendTestMailResponse$json = {
  '1': 'SendTestMailResponse',
};

/// Descriptor for `SendTestMailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendTestMailResponseDescriptor =
    $convert.base64Decode('ChRTZW5kVGVzdE1haWxSZXNwb25zZQ==');

const $core.Map<$core.String, $core.dynamic> MailServiceBase$json = {
  '1': 'MailService',
  '2': [
    {
      '1': 'GetMailSettings',
      '2': '.adminaxis.v1.GetMailSettingsRequest',
      '3': '.adminaxis.v1.GetMailSettingsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UpdateMailSettings',
      '2': '.adminaxis.v1.UpdateMailSettingsRequest',
      '3': '.adminaxis.v1.UpdateMailSettingsResponse'
    },
    {
      '1': 'SendTestMail',
      '2': '.adminaxis.v1.SendTestMailRequest',
      '3': '.adminaxis.v1.SendTestMailResponse'
    },
  ],
};

@$core.Deprecated('Use mailServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    MailServiceBase$messageJson = {
  '.adminaxis.v1.GetMailSettingsRequest': GetMailSettingsRequest$json,
  '.adminaxis.v1.GetMailSettingsResponse': GetMailSettingsResponse$json,
  '.adminaxis.v1.MailSettings': MailSettings$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.UpdateMailSettingsRequest': UpdateMailSettingsRequest$json,
  '.adminaxis.v1.UpdateMailSettingsResponse': UpdateMailSettingsResponse$json,
  '.adminaxis.v1.SendTestMailRequest': SendTestMailRequest$json,
  '.adminaxis.v1.SendTestMailResponse': SendTestMailResponse$json,
};

/// Descriptor for `MailService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List mailServiceDescriptor = $convert.base64Decode(
    'CgtNYWlsU2VydmljZRJjCg9HZXRNYWlsU2V0dGluZ3MSJC5hZG1pbmF4aXMudjEuR2V0TWFpbF'
    'NldHRpbmdzUmVxdWVzdBolLmFkbWluYXhpcy52MS5HZXRNYWlsU2V0dGluZ3NSZXNwb25zZSID'
    'kAIBEmcKElVwZGF0ZU1haWxTZXR0aW5ncxInLmFkbWluYXhpcy52MS5VcGRhdGVNYWlsU2V0dG'
    'luZ3NSZXF1ZXN0GiguYWRtaW5heGlzLnYxLlVwZGF0ZU1haWxTZXR0aW5nc1Jlc3BvbnNlElUK'
    'DFNlbmRUZXN0TWFpbBIhLmFkbWluYXhpcy52MS5TZW5kVGVzdE1haWxSZXF1ZXN0GiIuYWRtaW'
    '5heGlzLnYxLlNlbmRUZXN0TWFpbFJlc3BvbnNl');
