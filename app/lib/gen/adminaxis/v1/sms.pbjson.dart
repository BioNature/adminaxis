// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/sms.proto.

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

@$core.Deprecated('Use smsGatewayDescriptor instead')
const SmsGateway$json = {
  '1': 'SmsGateway',
  '2': [
    {'1': 'script_name', '3': 1, '4': 1, '5': 9, '10': 'scriptName'},
    {'1': 'script_sha256', '3': 2, '4': 1, '5': 9, '10': 'scriptSha256'},
    {'1': 'address', '3': 3, '4': 1, '5': 9, '10': 'address'},
    {'1': 'login', '3': 4, '4': 1, '5': 9, '10': 'login'},
    {'1': 'password_set', '3': 5, '4': 1, '5': 8, '10': 'passwordSet'},
    {'1': 'configured_by', '3': 6, '4': 1, '5': 9, '10': 'configuredBy'},
    {
      '1': 'configure_time',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'configureTime'
    },
    {
      '1': 'activate_time',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'activateTime'
    },
  ],
};

/// Descriptor for `SmsGateway`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List smsGatewayDescriptor = $convert.base64Decode(
    'CgpTbXNHYXRld2F5Eh8KC3NjcmlwdF9uYW1lGAEgASgJUgpzY3JpcHROYW1lEiMKDXNjcmlwdF'
    '9zaGEyNTYYAiABKAlSDHNjcmlwdFNoYTI1NhIYCgdhZGRyZXNzGAMgASgJUgdhZGRyZXNzEhQK'
    'BWxvZ2luGAQgASgJUgVsb2dpbhIhCgxwYXNzd29yZF9zZXQYBSABKAhSC3Bhc3N3b3JkU2V0Ei'
    'MKDWNvbmZpZ3VyZWRfYnkYBiABKAlSDGNvbmZpZ3VyZWRCeRJBCg5jb25maWd1cmVfdGltZRgH'
    'IAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSDWNvbmZpZ3VyZVRpbWUSPwoNYWN0aX'
    'ZhdGVfdGltZRgIIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSDGFjdGl2YXRlVGlt'
    'ZQ==');

@$core.Deprecated('Use smsPendingSetupDescriptor instead')
const SmsPendingSetup$json = {
  '1': 'SmsPendingSetup',
  '2': [
    {
      '1': 'gateway',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SmsGateway',
      '10': 'gateway'
    },
    {'1': 'test_phone', '3': 2, '4': 1, '5': 9, '10': 'testPhone'},
    {
      '1': 'expire_time',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expireTime'
    },
    {'1': 'attempts_left', '3': 4, '4': 1, '5': 5, '10': 'attemptsLeft'},
  ],
};

/// Descriptor for `SmsPendingSetup`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List smsPendingSetupDescriptor = $convert.base64Decode(
    'Cg9TbXNQZW5kaW5nU2V0dXASMgoHZ2F0ZXdheRgBIAEoCzIYLmFkbWluYXhpcy52MS5TbXNHYX'
    'Rld2F5UgdnYXRld2F5Eh0KCnRlc3RfcGhvbmUYAiABKAlSCXRlc3RQaG9uZRI7CgtleHBpcmVf'
    'dGltZRgDIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCmV4cGlyZVRpbWUSIwoNYX'
    'R0ZW1wdHNfbGVmdBgEIAEoBVIMYXR0ZW1wdHNMZWZ0');

@$core.Deprecated('Use getSmsStatusRequestDescriptor instead')
const GetSmsStatusRequest$json = {
  '1': 'GetSmsStatusRequest',
};

/// Descriptor for `GetSmsStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSmsStatusRequestDescriptor =
    $convert.base64Decode('ChNHZXRTbXNTdGF0dXNSZXF1ZXN0');

@$core.Deprecated('Use getSmsStatusResponseDescriptor instead')
const GetSmsStatusResponse$json = {
  '1': 'GetSmsStatusResponse',
  '2': [
    {'1': 'active', '3': 1, '4': 1, '5': 8, '10': 'active'},
    {
      '1': 'gateway',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SmsGateway',
      '10': 'gateway'
    },
    {
      '1': 'pending',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SmsPendingSetup',
      '10': 'pending'
    },
  ],
};

/// Descriptor for `GetSmsStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSmsStatusResponseDescriptor = $convert.base64Decode(
    'ChRHZXRTbXNTdGF0dXNSZXNwb25zZRIWCgZhY3RpdmUYASABKAhSBmFjdGl2ZRIyCgdnYXRld2'
    'F5GAIgASgLMhguYWRtaW5heGlzLnYxLlNtc0dhdGV3YXlSB2dhdGV3YXkSNwoHcGVuZGluZxgD'
    'IAEoCzIdLmFkbWluYXhpcy52MS5TbXNQZW5kaW5nU2V0dXBSB3BlbmRpbmc=');

@$core.Deprecated('Use startSmsSetupRequestDescriptor instead')
const StartSmsSetupRequest$json = {
  '1': 'StartSmsSetupRequest',
  '2': [
    {'1': 'script', '3': 1, '4': 1, '5': 12, '10': 'script'},
    {'1': 'script_name', '3': 2, '4': 1, '5': 9, '10': 'scriptName'},
    {'1': 'keep_script', '3': 3, '4': 1, '5': 8, '10': 'keepScript'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'login', '3': 5, '4': 1, '5': 9, '10': 'login'},
    {'1': 'password', '3': 6, '4': 1, '5': 9, '10': 'password'},
    {'1': 'keep_password', '3': 7, '4': 1, '5': 8, '10': 'keepPassword'},
    {'1': 'test_phone', '3': 8, '4': 1, '5': 9, '10': 'testPhone'},
  ],
};

/// Descriptor for `StartSmsSetupRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startSmsSetupRequestDescriptor = $convert.base64Decode(
    'ChRTdGFydFNtc1NldHVwUmVxdWVzdBIWCgZzY3JpcHQYASABKAxSBnNjcmlwdBIfCgtzY3JpcH'
    'RfbmFtZRgCIAEoCVIKc2NyaXB0TmFtZRIfCgtrZWVwX3NjcmlwdBgDIAEoCFIKa2VlcFNjcmlw'
    'dBIYCgdhZGRyZXNzGAQgASgJUgdhZGRyZXNzEhQKBWxvZ2luGAUgASgJUgVsb2dpbhIaCghwYX'
    'Nzd29yZBgGIAEoCVIIcGFzc3dvcmQSIwoNa2VlcF9wYXNzd29yZBgHIAEoCFIMa2VlcFBhc3N3'
    'b3JkEh0KCnRlc3RfcGhvbmUYCCABKAlSCXRlc3RQaG9uZQ==');

@$core.Deprecated('Use startSmsSetupResponseDescriptor instead')
const StartSmsSetupResponse$json = {
  '1': 'StartSmsSetupResponse',
  '2': [
    {
      '1': 'pending',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SmsPendingSetup',
      '10': 'pending'
    },
  ],
};

/// Descriptor for `StartSmsSetupResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startSmsSetupResponseDescriptor = $convert.base64Decode(
    'ChVTdGFydFNtc1NldHVwUmVzcG9uc2USNwoHcGVuZGluZxgBIAEoCzIdLmFkbWluYXhpcy52MS'
    '5TbXNQZW5kaW5nU2V0dXBSB3BlbmRpbmc=');

@$core.Deprecated('Use confirmSmsSetupRequestDescriptor instead')
const ConfirmSmsSetupRequest$json = {
  '1': 'ConfirmSmsSetupRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `ConfirmSmsSetupRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmSmsSetupRequestDescriptor =
    $convert.base64Decode(
        'ChZDb25maXJtU21zU2V0dXBSZXF1ZXN0EhIKBGNvZGUYASABKAlSBGNvZGU=');

@$core.Deprecated('Use confirmSmsSetupResponseDescriptor instead')
const ConfirmSmsSetupResponse$json = {
  '1': 'ConfirmSmsSetupResponse',
  '2': [
    {
      '1': 'gateway',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SmsGateway',
      '10': 'gateway'
    },
  ],
};

/// Descriptor for `ConfirmSmsSetupResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmSmsSetupResponseDescriptor =
    $convert.base64Decode(
        'ChdDb25maXJtU21zU2V0dXBSZXNwb25zZRIyCgdnYXRld2F5GAEgASgLMhguYWRtaW5heGlzLn'
        'YxLlNtc0dhdGV3YXlSB2dhdGV3YXk=');

@$core.Deprecated('Use cancelSmsSetupRequestDescriptor instead')
const CancelSmsSetupRequest$json = {
  '1': 'CancelSmsSetupRequest',
};

/// Descriptor for `CancelSmsSetupRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelSmsSetupRequestDescriptor =
    $convert.base64Decode('ChVDYW5jZWxTbXNTZXR1cFJlcXVlc3Q=');

@$core.Deprecated('Use cancelSmsSetupResponseDescriptor instead')
const CancelSmsSetupResponse$json = {
  '1': 'CancelSmsSetupResponse',
};

/// Descriptor for `CancelSmsSetupResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelSmsSetupResponseDescriptor =
    $convert.base64Decode('ChZDYW5jZWxTbXNTZXR1cFJlc3BvbnNl');

@$core.Deprecated('Use smsContactDescriptor instead')
const SmsContact$json = {
  '1': 'SmsContact',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'mobile', '3': 3, '4': 1, '5': 9, '10': 'mobile'},
  ],
};

/// Descriptor for `SmsContact`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List smsContactDescriptor = $convert.base64Decode(
    'CgpTbXNDb250YWN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZRIhCgxkaXNwbGF5X25hbW'
    'UYAiABKAlSC2Rpc3BsYXlOYW1lEhYKBm1vYmlsZRgDIAEoCVIGbW9iaWxl');

@$core.Deprecated('Use listSmsContactsRequestDescriptor instead')
const ListSmsContactsRequest$json = {
  '1': 'ListSmsContactsRequest',
};

/// Descriptor for `ListSmsContactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSmsContactsRequestDescriptor =
    $convert.base64Decode('ChZMaXN0U21zQ29udGFjdHNSZXF1ZXN0');

@$core.Deprecated('Use listSmsContactsResponseDescriptor instead')
const ListSmsContactsResponse$json = {
  '1': 'ListSmsContactsResponse',
  '2': [
    {
      '1': 'contacts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.SmsContact',
      '10': 'contacts'
    },
  ],
};

/// Descriptor for `ListSmsContactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSmsContactsResponseDescriptor =
    $convert.base64Decode(
        'ChdMaXN0U21zQ29udGFjdHNSZXNwb25zZRI0Cghjb250YWN0cxgBIAMoCzIYLmFkbWluYXhpcy'
        '52MS5TbXNDb250YWN0Ughjb250YWN0cw==');

@$core.Deprecated('Use smsRecipientDescriptor instead')
const SmsRecipient$json = {
  '1': 'SmsRecipient',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '9': 0, '10': 'username'},
    {'1': 'phone', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'phone'},
  ],
  '8': [
    {'1': 'target'},
  ],
};

/// Descriptor for `SmsRecipient`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List smsRecipientDescriptor = $convert.base64Decode(
    'CgxTbXNSZWNpcGllbnQSHAoIdXNlcm5hbWUYASABKAlIAFIIdXNlcm5hbWUSFgoFcGhvbmUYAi'
    'ABKAlIAFIFcGhvbmVCCAoGdGFyZ2V0');

@$core.Deprecated('Use sendSmsRequestDescriptor instead')
const SendSmsRequest$json = {
  '1': 'SendSmsRequest',
  '2': [
    {'1': 'message', '3': 1, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'recipients',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.SmsRecipient',
      '10': 'recipients'
    },
  ],
};

/// Descriptor for `SendSmsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendSmsRequestDescriptor = $convert.base64Decode(
    'Cg5TZW5kU21zUmVxdWVzdBIYCgdtZXNzYWdlGAEgASgJUgdtZXNzYWdlEjoKCnJlY2lwaWVudH'
    'MYAiADKAsyGi5hZG1pbmF4aXMudjEuU21zUmVjaXBpZW50UgpyZWNpcGllbnRz');

@$core.Deprecated('Use sendSmsResponseDescriptor instead')
const SendSmsResponse$json = {
  '1': 'SendSmsResponse',
  '2': [
    {
      '1': 'sms',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.SentSms',
      '10': 'sms'
    },
  ],
};

/// Descriptor for `SendSmsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendSmsResponseDescriptor = $convert.base64Decode(
    'Cg9TZW5kU21zUmVzcG9uc2USJwoDc21zGAEgASgLMhUuYWRtaW5heGlzLnYxLlNlbnRTbXNSA3'
    'Ntcw==');

@$core.Deprecated('Use smsDeliveryDescriptor instead')
const SmsDelivery$json = {
  '1': 'SmsDelivery',
  '2': [
    {'1': 'phone', '3': 1, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 3, '4': 1, '5': 9, '10': 'displayName'},
    {'1': 'sent', '3': 4, '4': 1, '5': 8, '10': 'sent'},
    {'1': 'error', '3': 5, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SmsDelivery`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List smsDeliveryDescriptor = $convert.base64Decode(
    'CgtTbXNEZWxpdmVyeRIUCgVwaG9uZRgBIAEoCVIFcGhvbmUSGgoIdXNlcm5hbWUYAiABKAlSCH'
    'VzZXJuYW1lEiEKDGRpc3BsYXlfbmFtZRgDIAEoCVILZGlzcGxheU5hbWUSEgoEc2VudBgEIAEo'
    'CFIEc2VudBIUCgVlcnJvchgFIAEoCVIFZXJyb3I=');

@$core.Deprecated('Use sentSmsDescriptor instead')
const SentSms$json = {
  '1': 'SentSms',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {
      '1': 'send_time',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'sendTime'
    },
    {'1': 'sender', '3': 3, '4': 1, '5': 9, '10': 'sender'},
    {'1': 'message', '3': 4, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'deliveries',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.SmsDelivery',
      '10': 'deliveries'
    },
  ],
};

/// Descriptor for `SentSms`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sentSmsDescriptor = $convert.base64Decode(
    'CgdTZW50U21zEg4KAmlkGAEgASgDUgJpZBI3CglzZW5kX3RpbWUYAiABKAsyGi5nb29nbGUucH'
    'JvdG9idWYuVGltZXN0YW1wUghzZW5kVGltZRIWCgZzZW5kZXIYAyABKAlSBnNlbmRlchIYCgdt'
    'ZXNzYWdlGAQgASgJUgdtZXNzYWdlEjkKCmRlbGl2ZXJpZXMYBSADKAsyGS5hZG1pbmF4aXMudj'
    'EuU21zRGVsaXZlcnlSCmRlbGl2ZXJpZXM=');

@$core.Deprecated('Use listSentSmsRequestDescriptor instead')
const ListSentSmsRequest$json = {
  '1': 'ListSentSmsRequest',
  '2': [
    {'1': 'page_size', '3': 1, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'before_id', '3': 2, '4': 1, '5': 3, '10': 'beforeId'},
  ],
};

/// Descriptor for `ListSentSmsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSentSmsRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0U2VudFNtc1JlcXVlc3QSGwoJcGFnZV9zaXplGAEgASgFUghwYWdlU2l6ZRIbCgliZW'
    'ZvcmVfaWQYAiABKANSCGJlZm9yZUlk');

@$core.Deprecated('Use listSentSmsResponseDescriptor instead')
const ListSentSmsResponse$json = {
  '1': 'ListSentSmsResponse',
  '2': [
    {
      '1': 'messages',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.SentSms',
      '10': 'messages'
    },
    {'1': 'next_before_id', '3': 2, '4': 1, '5': 3, '10': 'nextBeforeId'},
  ],
};

/// Descriptor for `ListSentSmsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSentSmsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0U2VudFNtc1Jlc3BvbnNlEjEKCG1lc3NhZ2VzGAEgAygLMhUuYWRtaW5heGlzLnYxLl'
    'NlbnRTbXNSCG1lc3NhZ2VzEiQKDm5leHRfYmVmb3JlX2lkGAIgASgDUgxuZXh0QmVmb3JlSWQ=');

const $core.Map<$core.String, $core.dynamic> SmsServiceBase$json = {
  '1': 'SmsService',
  '2': [
    {
      '1': 'GetSmsStatus',
      '2': '.adminaxis.v1.GetSmsStatusRequest',
      '3': '.adminaxis.v1.GetSmsStatusResponse',
      '4': {'34': 1},
    },
    {
      '1': 'StartSmsSetup',
      '2': '.adminaxis.v1.StartSmsSetupRequest',
      '3': '.adminaxis.v1.StartSmsSetupResponse'
    },
    {
      '1': 'ConfirmSmsSetup',
      '2': '.adminaxis.v1.ConfirmSmsSetupRequest',
      '3': '.adminaxis.v1.ConfirmSmsSetupResponse'
    },
    {
      '1': 'CancelSmsSetup',
      '2': '.adminaxis.v1.CancelSmsSetupRequest',
      '3': '.adminaxis.v1.CancelSmsSetupResponse'
    },
    {
      '1': 'ListSmsContacts',
      '2': '.adminaxis.v1.ListSmsContactsRequest',
      '3': '.adminaxis.v1.ListSmsContactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SendSms',
      '2': '.adminaxis.v1.SendSmsRequest',
      '3': '.adminaxis.v1.SendSmsResponse'
    },
    {
      '1': 'ListSentSms',
      '2': '.adminaxis.v1.ListSentSmsRequest',
      '3': '.adminaxis.v1.ListSentSmsResponse',
      '4': {'34': 1},
    },
  ],
};

@$core.Deprecated('Use smsServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    SmsServiceBase$messageJson = {
  '.adminaxis.v1.GetSmsStatusRequest': GetSmsStatusRequest$json,
  '.adminaxis.v1.GetSmsStatusResponse': GetSmsStatusResponse$json,
  '.adminaxis.v1.SmsGateway': SmsGateway$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.adminaxis.v1.SmsPendingSetup': SmsPendingSetup$json,
  '.adminaxis.v1.StartSmsSetupRequest': StartSmsSetupRequest$json,
  '.adminaxis.v1.StartSmsSetupResponse': StartSmsSetupResponse$json,
  '.adminaxis.v1.ConfirmSmsSetupRequest': ConfirmSmsSetupRequest$json,
  '.adminaxis.v1.ConfirmSmsSetupResponse': ConfirmSmsSetupResponse$json,
  '.adminaxis.v1.CancelSmsSetupRequest': CancelSmsSetupRequest$json,
  '.adminaxis.v1.CancelSmsSetupResponse': CancelSmsSetupResponse$json,
  '.adminaxis.v1.ListSmsContactsRequest': ListSmsContactsRequest$json,
  '.adminaxis.v1.ListSmsContactsResponse': ListSmsContactsResponse$json,
  '.adminaxis.v1.SmsContact': SmsContact$json,
  '.adminaxis.v1.SendSmsRequest': SendSmsRequest$json,
  '.adminaxis.v1.SmsRecipient': SmsRecipient$json,
  '.adminaxis.v1.SendSmsResponse': SendSmsResponse$json,
  '.adminaxis.v1.SentSms': SentSms$json,
  '.adminaxis.v1.SmsDelivery': SmsDelivery$json,
  '.adminaxis.v1.ListSentSmsRequest': ListSentSmsRequest$json,
  '.adminaxis.v1.ListSentSmsResponse': ListSentSmsResponse$json,
};

/// Descriptor for `SmsService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List smsServiceDescriptor = $convert.base64Decode(
    'CgpTbXNTZXJ2aWNlEloKDEdldFNtc1N0YXR1cxIhLmFkbWluYXhpcy52MS5HZXRTbXNTdGF0dX'
    'NSZXF1ZXN0GiIuYWRtaW5heGlzLnYxLkdldFNtc1N0YXR1c1Jlc3BvbnNlIgOQAgESWAoNU3Rh'
    'cnRTbXNTZXR1cBIiLmFkbWluYXhpcy52MS5TdGFydFNtc1NldHVwUmVxdWVzdBojLmFkbWluYX'
    'hpcy52MS5TdGFydFNtc1NldHVwUmVzcG9uc2USXgoPQ29uZmlybVNtc1NldHVwEiQuYWRtaW5h'
    'eGlzLnYxLkNvbmZpcm1TbXNTZXR1cFJlcXVlc3QaJS5hZG1pbmF4aXMudjEuQ29uZmlybVNtc1'
    'NldHVwUmVzcG9uc2USWwoOQ2FuY2VsU21zU2V0dXASIy5hZG1pbmF4aXMudjEuQ2FuY2VsU21z'
    'U2V0dXBSZXF1ZXN0GiQuYWRtaW5heGlzLnYxLkNhbmNlbFNtc1NldHVwUmVzcG9uc2USYwoPTG'
    'lzdFNtc0NvbnRhY3RzEiQuYWRtaW5heGlzLnYxLkxpc3RTbXNDb250YWN0c1JlcXVlc3QaJS5h'
    'ZG1pbmF4aXMudjEuTGlzdFNtc0NvbnRhY3RzUmVzcG9uc2UiA5ACARJGCgdTZW5kU21zEhwuYW'
    'RtaW5heGlzLnYxLlNlbmRTbXNSZXF1ZXN0Gh0uYWRtaW5heGlzLnYxLlNlbmRTbXNSZXNwb25z'
    'ZRJXCgtMaXN0U2VudFNtcxIgLmFkbWluYXhpcy52MS5MaXN0U2VudFNtc1JlcXVlc3QaIS5hZG'
    '1pbmF4aXMudjEuTGlzdFNlbnRTbXNSZXNwb25zZSIDkAIB');
