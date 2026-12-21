// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/mail.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

/// MailSecurity is how the connection to the SMTP server is encrypted.
class MailSecurity extends $pb.ProtobufEnum {
  static const MailSecurity MAIL_SECURITY_UNSPECIFIED =
      MailSecurity._(0, _omitEnumNames ? '' : 'MAIL_SECURITY_UNSPECIFIED');

  /// STARTTLS after connecting, usually port 587.
  static const MailSecurity MAIL_SECURITY_STARTTLS =
      MailSecurity._(1, _omitEnumNames ? '' : 'MAIL_SECURITY_STARTTLS');

  /// TLS from the start, usually port 465.
  static const MailSecurity MAIL_SECURITY_TLS =
      MailSecurity._(2, _omitEnumNames ? '' : 'MAIL_SECURITY_TLS');

  /// No encryption, usually port 25: only a relay in the company network
  /// that needs no login.
  static const MailSecurity MAIL_SECURITY_NONE =
      MailSecurity._(3, _omitEnumNames ? '' : 'MAIL_SECURITY_NONE');

  static const $core.List<MailSecurity> values = <MailSecurity>[
    MAIL_SECURITY_UNSPECIFIED,
    MAIL_SECURITY_STARTTLS,
    MAIL_SECURITY_TLS,
    MAIL_SECURITY_NONE,
  ];

  static final $core.List<MailSecurity?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static MailSecurity? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const MailSecurity._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
