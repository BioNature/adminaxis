// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/change_request.proto.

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
    as $2;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pbjson.dart'
    as $0;

import 'user.pbjson.dart' as $1;

@$core.Deprecated('Use changeRequestStateDescriptor instead')
const ChangeRequestState$json = {
  '1': 'ChangeRequestState',
  '2': [
    {'1': 'CHANGE_REQUEST_STATE_UNSPECIFIED', '2': 0},
    {'1': 'CHANGE_REQUEST_STATE_PENDING', '2': 1},
    {'1': 'CHANGE_REQUEST_STATE_APPROVED', '2': 2},
    {'1': 'CHANGE_REQUEST_STATE_REJECTED', '2': 3},
    {'1': 'CHANGE_REQUEST_STATE_CANCELLED', '2': 4},
  ],
};

/// Descriptor for `ChangeRequestState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List changeRequestStateDescriptor = $convert.base64Decode(
    'ChJDaGFuZ2VSZXF1ZXN0U3RhdGUSJAogQ0hBTkdFX1JFUVVFU1RfU1RBVEVfVU5TUEVDSUZJRU'
    'QQABIgChxDSEFOR0VfUkVRVUVTVF9TVEFURV9QRU5ESU5HEAESIQodQ0hBTkdFX1JFUVVFU1Rf'
    'U1RBVEVfQVBQUk9WRUQQAhIhCh1DSEFOR0VfUkVRVUVTVF9TVEFURV9SRUpFQ1RFRBADEiIKHk'
    'NIQU5HRV9SRVFVRVNUX1NUQVRFX0NBTkNFTExFRBAE');

@$core.Deprecated('Use fieldChangeDescriptor instead')
const FieldChange$json = {
  '1': 'FieldChange',
  '2': [
    {'1': 'field', '3': 1, '4': 1, '5': 9, '10': 'field'},
    {'1': 'old_value', '3': 2, '4': 1, '5': 9, '10': 'oldValue'},
    {'1': 'new_value', '3': 3, '4': 1, '5': 9, '10': 'newValue'},
  ],
};

/// Descriptor for `FieldChange`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fieldChangeDescriptor = $convert.base64Decode(
    'CgtGaWVsZENoYW5nZRIUCgVmaWVsZBgBIAEoCVIFZmllbGQSGwoJb2xkX3ZhbHVlGAIgASgJUg'
    'hvbGRWYWx1ZRIbCgluZXdfdmFsdWUYAyABKAlSCG5ld1ZhbHVl');

@$core.Deprecated('Use changeRequestDescriptor instead')
const ChangeRequest$json = {
  '1': 'ChangeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'display_name', '3': 3, '4': 1, '5': 9, '10': 'displayName'},
    {
      '1': 'changes',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.FieldChange',
      '10': 'changes'
    },
    {'1': 'comment', '3': 5, '4': 1, '5': 9, '10': 'comment'},
    {
      '1': 'state',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.ChangeRequestState',
      '10': 'state'
    },
    {
      '1': 'create_time',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createTime'
    },
    {'1': 'decided_by', '3': 8, '4': 1, '5': 9, '10': 'decidedBy'},
    {
      '1': 'decide_time',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'decideTime'
    },
    {'1': 'decision_comment', '3': 10, '4': 1, '5': 9, '10': 'decisionComment'},
  ],
};

/// Descriptor for `ChangeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List changeRequestDescriptor = $convert.base64Decode(
    'Cg1DaGFuZ2VSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm'
    '5hbWUSIQoMZGlzcGxheV9uYW1lGAMgASgJUgtkaXNwbGF5TmFtZRIzCgdjaGFuZ2VzGAQgAygL'
    'MhkuYWRtaW5heGlzLnYxLkZpZWxkQ2hhbmdlUgdjaGFuZ2VzEhgKB2NvbW1lbnQYBSABKAlSB2'
    'NvbW1lbnQSNgoFc3RhdGUYBiABKA4yIC5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFN0YXRl'
    'UgVzdGF0ZRI7CgtjcmVhdGVfdGltZRgHIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbX'
    'BSCmNyZWF0ZVRpbWUSHQoKZGVjaWRlZF9ieRgIIAEoCVIJZGVjaWRlZEJ5EjsKC2RlY2lkZV90'
    'aW1lGAkgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIKZGVjaWRlVGltZRIpChBkZW'
    'Npc2lvbl9jb21tZW50GAogASgJUg9kZWNpc2lvbkNvbW1lbnQ=');

@$core.Deprecated('Use createChangeRequestRequestDescriptor instead')
const CreateChangeRequestRequest$json = {
  '1': 'CreateChangeRequestRequest',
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
    {'1': 'comment', '3': 3, '4': 1, '5': 9, '10': 'comment'},
  ],
};

/// Descriptor for `CreateChangeRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createChangeRequestRequestDescriptor =
    $convert.base64Decode(
        'ChpDcmVhdGVDaGFuZ2VSZXF1ZXN0UmVxdWVzdBImCgR1c2VyGAEgASgLMhIuYWRtaW5heGlzLn'
        'YxLlVzZXJSBHVzZXISOwoLdXBkYXRlX21hc2sYAiABKAsyGi5nb29nbGUucHJvdG9idWYuRmll'
        'bGRNYXNrUgp1cGRhdGVNYXNrEhgKB2NvbW1lbnQYAyABKAlSB2NvbW1lbnQ=');

@$core.Deprecated('Use createChangeRequestResponseDescriptor instead')
const CreateChangeRequestResponse$json = {
  '1': 'CreateChangeRequestResponse',
  '2': [
    {
      '1': 'change_request',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ChangeRequest',
      '10': 'changeRequest'
    },
  ],
};

/// Descriptor for `CreateChangeRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createChangeRequestResponseDescriptor =
    $convert.base64Decode(
        'ChtDcmVhdGVDaGFuZ2VSZXF1ZXN0UmVzcG9uc2USQgoOY2hhbmdlX3JlcXVlc3QYASABKAsyGy'
        '5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFINY2hhbmdlUmVxdWVzdA==');

@$core.Deprecated('Use listChangeRequestsRequestDescriptor instead')
const ListChangeRequestsRequest$json = {
  '1': 'ListChangeRequestsRequest',
  '2': [
    {'1': 'mine', '3': 1, '4': 1, '5': 8, '10': 'mine'},
    {
      '1': 'state',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.adminaxis.v1.ChangeRequestState',
      '10': 'state'
    },
  ],
};

/// Descriptor for `ListChangeRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listChangeRequestsRequestDescriptor =
    $convert.base64Decode(
        'ChlMaXN0Q2hhbmdlUmVxdWVzdHNSZXF1ZXN0EhIKBG1pbmUYASABKAhSBG1pbmUSNgoFc3RhdG'
        'UYAiABKA4yIC5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFN0YXRlUgVzdGF0ZQ==');

@$core.Deprecated('Use listChangeRequestsResponseDescriptor instead')
const ListChangeRequestsResponse$json = {
  '1': 'ListChangeRequestsResponse',
  '2': [
    {
      '1': 'change_requests',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.adminaxis.v1.ChangeRequest',
      '10': 'changeRequests'
    },
  ],
};

/// Descriptor for `ListChangeRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listChangeRequestsResponseDescriptor =
    $convert.base64Decode(
        'ChpMaXN0Q2hhbmdlUmVxdWVzdHNSZXNwb25zZRJECg9jaGFuZ2VfcmVxdWVzdHMYASADKAsyGy'
        '5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFIOY2hhbmdlUmVxdWVzdHM=');

@$core.Deprecated('Use approveChangeRequestRequestDescriptor instead')
const ApproveChangeRequestRequest$json = {
  '1': 'ApproveChangeRequestRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'comment', '3': 2, '4': 1, '5': 9, '10': 'comment'},
  ],
};

/// Descriptor for `ApproveChangeRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List approveChangeRequestRequestDescriptor =
    $convert.base64Decode(
        'ChtBcHByb3ZlQ2hhbmdlUmVxdWVzdFJlcXVlc3QSDgoCaWQYASABKANSAmlkEhgKB2NvbW1lbn'
        'QYAiABKAlSB2NvbW1lbnQ=');

@$core.Deprecated('Use approveChangeRequestResponseDescriptor instead')
const ApproveChangeRequestResponse$json = {
  '1': 'ApproveChangeRequestResponse',
  '2': [
    {
      '1': 'change_request',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ChangeRequest',
      '10': 'changeRequest'
    },
  ],
};

/// Descriptor for `ApproveChangeRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List approveChangeRequestResponseDescriptor =
    $convert.base64Decode(
        'ChxBcHByb3ZlQ2hhbmdlUmVxdWVzdFJlc3BvbnNlEkIKDmNoYW5nZV9yZXF1ZXN0GAEgASgLMh'
        'suYWRtaW5heGlzLnYxLkNoYW5nZVJlcXVlc3RSDWNoYW5nZVJlcXVlc3Q=');

@$core.Deprecated('Use rejectChangeRequestRequestDescriptor instead')
const RejectChangeRequestRequest$json = {
  '1': 'RejectChangeRequestRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'comment', '3': 2, '4': 1, '5': 9, '10': 'comment'},
  ],
};

/// Descriptor for `RejectChangeRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rejectChangeRequestRequestDescriptor =
    $convert.base64Decode(
        'ChpSZWplY3RDaGFuZ2VSZXF1ZXN0UmVxdWVzdBIOCgJpZBgBIAEoA1ICaWQSGAoHY29tbWVudB'
        'gCIAEoCVIHY29tbWVudA==');

@$core.Deprecated('Use rejectChangeRequestResponseDescriptor instead')
const RejectChangeRequestResponse$json = {
  '1': 'RejectChangeRequestResponse',
  '2': [
    {
      '1': 'change_request',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ChangeRequest',
      '10': 'changeRequest'
    },
  ],
};

/// Descriptor for `RejectChangeRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rejectChangeRequestResponseDescriptor =
    $convert.base64Decode(
        'ChtSZWplY3RDaGFuZ2VSZXF1ZXN0UmVzcG9uc2USQgoOY2hhbmdlX3JlcXVlc3QYASABKAsyGy'
        '5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFINY2hhbmdlUmVxdWVzdA==');

@$core.Deprecated('Use cancelChangeRequestRequestDescriptor instead')
const CancelChangeRequestRequest$json = {
  '1': 'CancelChangeRequestRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `CancelChangeRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelChangeRequestRequestDescriptor =
    $convert.base64Decode(
        'ChpDYW5jZWxDaGFuZ2VSZXF1ZXN0UmVxdWVzdBIOCgJpZBgBIAEoA1ICaWQ=');

@$core.Deprecated('Use cancelChangeRequestResponseDescriptor instead')
const CancelChangeRequestResponse$json = {
  '1': 'CancelChangeRequestResponse',
  '2': [
    {
      '1': 'change_request',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.adminaxis.v1.ChangeRequest',
      '10': 'changeRequest'
    },
  ],
};

/// Descriptor for `CancelChangeRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelChangeRequestResponseDescriptor =
    $convert.base64Decode(
        'ChtDYW5jZWxDaGFuZ2VSZXF1ZXN0UmVzcG9uc2USQgoOY2hhbmdlX3JlcXVlc3QYASABKAsyGy'
        '5hZG1pbmF4aXMudjEuQ2hhbmdlUmVxdWVzdFINY2hhbmdlUmVxdWVzdA==');

const $core.Map<$core.String, $core.dynamic> ChangeRequestServiceBase$json = {
  '1': 'ChangeRequestService',
  '2': [
    {
      '1': 'CreateChangeRequest',
      '2': '.adminaxis.v1.CreateChangeRequestRequest',
      '3': '.adminaxis.v1.CreateChangeRequestResponse'
    },
    {
      '1': 'ListChangeRequests',
      '2': '.adminaxis.v1.ListChangeRequestsRequest',
      '3': '.adminaxis.v1.ListChangeRequestsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ApproveChangeRequest',
      '2': '.adminaxis.v1.ApproveChangeRequestRequest',
      '3': '.adminaxis.v1.ApproveChangeRequestResponse'
    },
    {
      '1': 'RejectChangeRequest',
      '2': '.adminaxis.v1.RejectChangeRequestRequest',
      '3': '.adminaxis.v1.RejectChangeRequestResponse'
    },
    {
      '1': 'CancelChangeRequest',
      '2': '.adminaxis.v1.CancelChangeRequestRequest',
      '3': '.adminaxis.v1.CancelChangeRequestResponse'
    },
  ],
};

@$core.Deprecated('Use changeRequestServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ChangeRequestServiceBase$messageJson = {
  '.adminaxis.v1.CreateChangeRequestRequest': CreateChangeRequestRequest$json,
  '.adminaxis.v1.User': $1.User$json,
  '.google.protobuf.Timestamp': $0.Timestamp$json,
  '.google.protobuf.FieldMask': $2.FieldMask$json,
  '.adminaxis.v1.CreateChangeRequestResponse': CreateChangeRequestResponse$json,
  '.adminaxis.v1.ChangeRequest': ChangeRequest$json,
  '.adminaxis.v1.FieldChange': FieldChange$json,
  '.adminaxis.v1.ListChangeRequestsRequest': ListChangeRequestsRequest$json,
  '.adminaxis.v1.ListChangeRequestsResponse': ListChangeRequestsResponse$json,
  '.adminaxis.v1.ApproveChangeRequestRequest': ApproveChangeRequestRequest$json,
  '.adminaxis.v1.ApproveChangeRequestResponse':
      ApproveChangeRequestResponse$json,
  '.adminaxis.v1.RejectChangeRequestRequest': RejectChangeRequestRequest$json,
  '.adminaxis.v1.RejectChangeRequestResponse': RejectChangeRequestResponse$json,
  '.adminaxis.v1.CancelChangeRequestRequest': CancelChangeRequestRequest$json,
  '.adminaxis.v1.CancelChangeRequestResponse': CancelChangeRequestResponse$json,
};

/// Descriptor for `ChangeRequestService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List changeRequestServiceDescriptor = $convert.base64Decode(
    'ChRDaGFuZ2VSZXF1ZXN0U2VydmljZRJqChNDcmVhdGVDaGFuZ2VSZXF1ZXN0EiguYWRtaW5heG'
    'lzLnYxLkNyZWF0ZUNoYW5nZVJlcXVlc3RSZXF1ZXN0GikuYWRtaW5heGlzLnYxLkNyZWF0ZUNo'
    'YW5nZVJlcXVlc3RSZXNwb25zZRJsChJMaXN0Q2hhbmdlUmVxdWVzdHMSJy5hZG1pbmF4aXMudj'
    'EuTGlzdENoYW5nZVJlcXVlc3RzUmVxdWVzdBooLmFkbWluYXhpcy52MS5MaXN0Q2hhbmdlUmVx'
    'dWVzdHNSZXNwb25zZSIDkAIBEm0KFEFwcHJvdmVDaGFuZ2VSZXF1ZXN0EikuYWRtaW5heGlzLn'
    'YxLkFwcHJvdmVDaGFuZ2VSZXF1ZXN0UmVxdWVzdBoqLmFkbWluYXhpcy52MS5BcHByb3ZlQ2hh'
    'bmdlUmVxdWVzdFJlc3BvbnNlEmoKE1JlamVjdENoYW5nZVJlcXVlc3QSKC5hZG1pbmF4aXMudj'
    'EuUmVqZWN0Q2hhbmdlUmVxdWVzdFJlcXVlc3QaKS5hZG1pbmF4aXMudjEuUmVqZWN0Q2hhbmdl'
    'UmVxdWVzdFJlc3BvbnNlEmoKE0NhbmNlbENoYW5nZVJlcXVlc3QSKC5hZG1pbmF4aXMudjEuQ2'
    'FuY2VsQ2hhbmdlUmVxdWVzdFJlcXVlc3QaKS5hZG1pbmF4aXMudjEuQ2FuY2VsQ2hhbmdlUmVx'
    'dWVzdFJlc3BvbnNl');
