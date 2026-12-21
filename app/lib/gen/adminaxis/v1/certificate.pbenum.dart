// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/certificate.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class CertificateAuthorityState extends $pb.ProtobufEnum {
  static const CertificateAuthorityState
      CERTIFICATE_AUTHORITY_STATE_UNSPECIFIED = CertificateAuthorityState._(
          0, _omitEnumNames ? '' : 'CERTIFICATE_AUTHORITY_STATE_UNSPECIFIED');

  /// No CA yet.
  static const CertificateAuthorityState
      CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED = CertificateAuthorityState._(
          1,
          _omitEnumNames ? '' : 'CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED');

  /// Created; waiting for the saved root key to be confirmed.
  static const CertificateAuthorityState
      CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP = CertificateAuthorityState._(
          2,
          _omitEnumNames ? '' : 'CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP');

  /// Working.
  static const CertificateAuthorityState CERTIFICATE_AUTHORITY_STATE_ACTIVE =
      CertificateAuthorityState._(
          3, _omitEnumNames ? '' : 'CERTIFICATE_AUTHORITY_STATE_ACTIVE');

  static const $core.List<CertificateAuthorityState> values =
      <CertificateAuthorityState>[
    CERTIFICATE_AUTHORITY_STATE_UNSPECIFIED,
    CERTIFICATE_AUTHORITY_STATE_NOT_INITIALIZED,
    CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP,
    CERTIFICATE_AUTHORITY_STATE_ACTIVE,
  ];

  static final $core.List<CertificateAuthorityState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static CertificateAuthorityState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const CertificateAuthorityState._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
