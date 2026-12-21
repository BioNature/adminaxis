// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/password_reset.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class GetPasswordResetOptionsRequest extends $pb.GeneratedMessage {
  factory GetPasswordResetOptionsRequest() =>
      GetPasswordResetOptionsRequest._();

  GetPasswordResetOptionsRequest._();

  factory GetPasswordResetOptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetOptionsRequest()..mergeFromBuffer(data, registry);
  factory GetPasswordResetOptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetOptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordResetOptionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordResetOptionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetOptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetOptionsRequest copyWith(
          void Function(GetPasswordResetOptionsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetPasswordResetOptionsRequest))
          as GetPasswordResetOptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordResetOptionsRequest() / GetPasswordResetOptionsRequest.new instead')
  static GetPasswordResetOptionsRequest create() =>
      GetPasswordResetOptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetPasswordResetOptionsRequest._();
  @$core.override
  GetPasswordResetOptionsRequest createEmptyInstance() =>
      GetPasswordResetOptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordResetOptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordResetOptionsRequest>(
          GetPasswordResetOptionsRequest.$_createMessage);
  static GetPasswordResetOptionsRequest? _defaultInstance;
}

class GetPasswordResetOptionsResponse extends $pb.GeneratedMessage {
  factory GetPasswordResetOptionsResponse({
    $core.bool? smsAvailable,
    $core.bool? emailAvailable,
  }) {
    final result = GetPasswordResetOptionsResponse._();
    if (smsAvailable != null) result.smsAvailable = smsAvailable;
    if (emailAvailable != null) result.emailAvailable = emailAvailable;
    return result;
  }

  GetPasswordResetOptionsResponse._();

  factory GetPasswordResetOptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetOptionsResponse()..mergeFromBuffer(data, registry);
  factory GetPasswordResetOptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetOptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordResetOptionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordResetOptionsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'smsAvailable')
    ..aOB(2, _omitFieldNames ? '' : 'emailAvailable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetOptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetOptionsResponse copyWith(
          void Function(GetPasswordResetOptionsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetPasswordResetOptionsResponse))
          as GetPasswordResetOptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordResetOptionsResponse() / GetPasswordResetOptionsResponse.new instead')
  static GetPasswordResetOptionsResponse create() =>
      GetPasswordResetOptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetPasswordResetOptionsResponse._();
  @$core.override
  GetPasswordResetOptionsResponse createEmptyInstance() =>
      GetPasswordResetOptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordResetOptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordResetOptionsResponse>(
          GetPasswordResetOptionsResponse.$_createMessage);
  static GetPasswordResetOptionsResponse? _defaultInstance;

  /// Reset by SMS code on the login screen works (the SMS module is active
  /// and accounts are managed by AdminAxis).
  @$pb.TagNumber(1)
  $core.bool get smsAvailable => $_getBF(0);
  @$pb.TagNumber(1)
  set smsAvailable($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSmsAvailable() => $_has(0);
  @$pb.TagNumber(1)
  void clearSmsAvailable() => $_clearField(1);

  /// Links by e-mail work (outgoing mail is set up).
  @$pb.TagNumber(2)
  $core.bool get emailAvailable => $_getBF(1);
  @$pb.TagNumber(2)
  set emailAvailable($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmailAvailable() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmailAvailable() => $_clearField(2);
}

class SendPasswordResetLinkRequest extends $pb.GeneratedMessage {
  factory SendPasswordResetLinkRequest({
    $core.String? username,
  }) {
    final result = SendPasswordResetLinkRequest._();
    if (username != null) result.username = username;
    return result;
  }

  SendPasswordResetLinkRequest._();

  factory SendPasswordResetLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendPasswordResetLinkRequest()..mergeFromBuffer(data, registry);
  factory SendPasswordResetLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendPasswordResetLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendPasswordResetLinkRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendPasswordResetLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPasswordResetLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPasswordResetLinkRequest copyWith(
          void Function(SendPasswordResetLinkRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SendPasswordResetLinkRequest))
          as SendPasswordResetLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendPasswordResetLinkRequest() / SendPasswordResetLinkRequest.new instead')
  static SendPasswordResetLinkRequest create() =>
      SendPasswordResetLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SendPasswordResetLinkRequest._();
  @$core.override
  SendPasswordResetLinkRequest createEmptyInstance() =>
      SendPasswordResetLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static SendPasswordResetLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendPasswordResetLinkRequest>(
          SendPasswordResetLinkRequest.$_createMessage);
  static SendPasswordResetLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class SendPasswordResetLinkResponse extends $pb.GeneratedMessage {
  factory SendPasswordResetLinkResponse({
    $core.String? email,
    $0.Timestamp? expireTime,
  }) {
    final result = SendPasswordResetLinkResponse._();
    if (email != null) result.email = email;
    if (expireTime != null) result.expireTime = expireTime;
    return result;
  }

  SendPasswordResetLinkResponse._();

  factory SendPasswordResetLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendPasswordResetLinkResponse()..mergeFromBuffer(data, registry);
  factory SendPasswordResetLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendPasswordResetLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendPasswordResetLinkResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendPasswordResetLinkResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'expireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPasswordResetLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPasswordResetLinkResponse copyWith(
          void Function(SendPasswordResetLinkResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SendPasswordResetLinkResponse))
          as SendPasswordResetLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendPasswordResetLinkResponse() / SendPasswordResetLinkResponse.new instead')
  static SendPasswordResetLinkResponse create() =>
      SendPasswordResetLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SendPasswordResetLinkResponse._();
  @$core.override
  SendPasswordResetLinkResponse createEmptyInstance() =>
      SendPasswordResetLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static SendPasswordResetLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendPasswordResetLinkResponse>(
          SendPasswordResetLinkResponse.$_createMessage);
  static SendPasswordResetLinkResponse? _defaultInstance;

  /// Where the link went.
  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Timestamp get expireTime => $_getN(1);
  @$pb.TagNumber(2)
  set expireTime($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasExpireTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpireTime() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureExpireTime() => $_ensure(1);
}

class StartSmsPasswordResetRequest extends $pb.GeneratedMessage {
  factory StartSmsPasswordResetRequest({
    $core.String? username,
  }) {
    final result = StartSmsPasswordResetRequest._();
    if (username != null) result.username = username;
    return result;
  }

  StartSmsPasswordResetRequest._();

  factory StartSmsPasswordResetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsPasswordResetRequest()..mergeFromBuffer(data, registry);
  factory StartSmsPasswordResetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsPasswordResetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartSmsPasswordResetRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: StartSmsPasswordResetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsPasswordResetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsPasswordResetRequest copyWith(
          void Function(StartSmsPasswordResetRequest) updates) =>
      super.copyWith(
              (message) => updates(message as StartSmsPasswordResetRequest))
          as StartSmsPasswordResetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartSmsPasswordResetRequest() / StartSmsPasswordResetRequest.new instead')
  static StartSmsPasswordResetRequest create() =>
      StartSmsPasswordResetRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartSmsPasswordResetRequest._();
  @$core.override
  StartSmsPasswordResetRequest createEmptyInstance() =>
      StartSmsPasswordResetRequest._();
  @$core.pragma('dart2js:noInline')
  static StartSmsPasswordResetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartSmsPasswordResetRequest>(
          StartSmsPasswordResetRequest.$_createMessage);
  static StartSmsPasswordResetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class StartSmsPasswordResetResponse extends $pb.GeneratedMessage {
  factory StartSmsPasswordResetResponse() => StartSmsPasswordResetResponse._();

  StartSmsPasswordResetResponse._();

  factory StartSmsPasswordResetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsPasswordResetResponse()..mergeFromBuffer(data, registry);
  factory StartSmsPasswordResetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsPasswordResetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartSmsPasswordResetResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: StartSmsPasswordResetResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsPasswordResetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsPasswordResetResponse copyWith(
          void Function(StartSmsPasswordResetResponse) updates) =>
      super.copyWith(
              (message) => updates(message as StartSmsPasswordResetResponse))
          as StartSmsPasswordResetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartSmsPasswordResetResponse() / StartSmsPasswordResetResponse.new instead')
  static StartSmsPasswordResetResponse create() =>
      StartSmsPasswordResetResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartSmsPasswordResetResponse._();
  @$core.override
  StartSmsPasswordResetResponse createEmptyInstance() =>
      StartSmsPasswordResetResponse._();
  @$core.pragma('dart2js:noInline')
  static StartSmsPasswordResetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartSmsPasswordResetResponse>(
          StartSmsPasswordResetResponse.$_createMessage);
  static StartSmsPasswordResetResponse? _defaultInstance;
}

class VerifySmsPasswordResetRequest extends $pb.GeneratedMessage {
  factory VerifySmsPasswordResetRequest({
    $core.String? username,
    $core.String? code,
  }) {
    final result = VerifySmsPasswordResetRequest._();
    if (username != null) result.username = username;
    if (code != null) result.code = code;
    return result;
  }

  VerifySmsPasswordResetRequest._();

  factory VerifySmsPasswordResetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifySmsPasswordResetRequest()..mergeFromBuffer(data, registry);
  factory VerifySmsPasswordResetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifySmsPasswordResetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifySmsPasswordResetRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: VerifySmsPasswordResetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifySmsPasswordResetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifySmsPasswordResetRequest copyWith(
          void Function(VerifySmsPasswordResetRequest) updates) =>
      super.copyWith(
              (message) => updates(message as VerifySmsPasswordResetRequest))
          as VerifySmsPasswordResetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifySmsPasswordResetRequest() / VerifySmsPasswordResetRequest.new instead')
  static VerifySmsPasswordResetRequest create() =>
      VerifySmsPasswordResetRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifySmsPasswordResetRequest._();
  @$core.override
  VerifySmsPasswordResetRequest createEmptyInstance() =>
      VerifySmsPasswordResetRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifySmsPasswordResetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifySmsPasswordResetRequest>(
          VerifySmsPasswordResetRequest.$_createMessage);
  static VerifySmsPasswordResetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class VerifySmsPasswordResetResponse extends $pb.GeneratedMessage {
  factory VerifySmsPasswordResetResponse({
    $core.String? resetToken,
    $0.Timestamp? expireTime,
  }) {
    final result = VerifySmsPasswordResetResponse._();
    if (resetToken != null) result.resetToken = resetToken;
    if (expireTime != null) result.expireTime = expireTime;
    return result;
  }

  VerifySmsPasswordResetResponse._();

  factory VerifySmsPasswordResetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifySmsPasswordResetResponse()..mergeFromBuffer(data, registry);
  factory VerifySmsPasswordResetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifySmsPasswordResetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifySmsPasswordResetResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: VerifySmsPasswordResetResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'resetToken')
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'expireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifySmsPasswordResetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifySmsPasswordResetResponse copyWith(
          void Function(VerifySmsPasswordResetResponse) updates) =>
      super.copyWith(
              (message) => updates(message as VerifySmsPasswordResetResponse))
          as VerifySmsPasswordResetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifySmsPasswordResetResponse() / VerifySmsPasswordResetResponse.new instead')
  static VerifySmsPasswordResetResponse create() =>
      VerifySmsPasswordResetResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifySmsPasswordResetResponse._();
  @$core.override
  VerifySmsPasswordResetResponse createEmptyInstance() =>
      VerifySmsPasswordResetResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifySmsPasswordResetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifySmsPasswordResetResponse>(
          VerifySmsPasswordResetResponse.$_createMessage);
  static VerifySmsPasswordResetResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get resetToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set resetToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResetToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearResetToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Timestamp get expireTime => $_getN(1);
  @$pb.TagNumber(2)
  set expireTime($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasExpireTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpireTime() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureExpireTime() => $_ensure(1);
}

class GetPasswordResetRequest extends $pb.GeneratedMessage {
  factory GetPasswordResetRequest({
    $core.String? resetToken,
  }) {
    final result = GetPasswordResetRequest._();
    if (resetToken != null) result.resetToken = resetToken;
    return result;
  }

  GetPasswordResetRequest._();

  factory GetPasswordResetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetRequest()..mergeFromBuffer(data, registry);
  factory GetPasswordResetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordResetRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordResetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'resetToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetRequest copyWith(
          void Function(GetPasswordResetRequest) updates) =>
      super.copyWith((message) => updates(message as GetPasswordResetRequest))
          as GetPasswordResetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordResetRequest() / GetPasswordResetRequest.new instead')
  static GetPasswordResetRequest create() => GetPasswordResetRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetPasswordResetRequest._();
  @$core.override
  GetPasswordResetRequest createEmptyInstance() => GetPasswordResetRequest._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordResetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordResetRequest>(
          GetPasswordResetRequest.$_createMessage);
  static GetPasswordResetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get resetToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set resetToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResetToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearResetToken() => $_clearField(1);
}

class GetPasswordResetResponse extends $pb.GeneratedMessage {
  factory GetPasswordResetResponse({
    $core.String? username,
    $core.String? displayName,
    $0.Timestamp? expireTime,
  }) {
    final result = GetPasswordResetResponse._();
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (expireTime != null) result.expireTime = expireTime;
    return result;
  }

  GetPasswordResetResponse._();

  factory GetPasswordResetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetResponse()..mergeFromBuffer(data, registry);
  factory GetPasswordResetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordResetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordResetResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordResetResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOM<$0.Timestamp>(3, _omitFieldNames ? '' : 'expireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordResetResponse copyWith(
          void Function(GetPasswordResetResponse) updates) =>
      super.copyWith((message) => updates(message as GetPasswordResetResponse))
          as GetPasswordResetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordResetResponse() / GetPasswordResetResponse.new instead')
  static GetPasswordResetResponse create() => GetPasswordResetResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetPasswordResetResponse._();
  @$core.override
  GetPasswordResetResponse createEmptyInstance() =>
      GetPasswordResetResponse._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordResetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordResetResponse>(
          GetPasswordResetResponse.$_createMessage);
  static GetPasswordResetResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  @$pb.TagNumber(3)
  $0.Timestamp get expireTime => $_getN(2);
  @$pb.TagNumber(3)
  set expireTime($0.Timestamp value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasExpireTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpireTime() => $_clearField(3);
  @$pb.TagNumber(3)
  $0.Timestamp ensureExpireTime() => $_ensure(2);
}

class CompletePasswordResetRequest extends $pb.GeneratedMessage {
  factory CompletePasswordResetRequest({
    $core.String? resetToken,
    $core.String? newPassword,
  }) {
    final result = CompletePasswordResetRequest._();
    if (resetToken != null) result.resetToken = resetToken;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  CompletePasswordResetRequest._();

  factory CompletePasswordResetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompletePasswordResetRequest()..mergeFromBuffer(data, registry);
  factory CompletePasswordResetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompletePasswordResetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompletePasswordResetRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CompletePasswordResetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'resetToken')
    ..aOS(2, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompletePasswordResetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompletePasswordResetRequest copyWith(
          void Function(CompletePasswordResetRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CompletePasswordResetRequest))
          as CompletePasswordResetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompletePasswordResetRequest() / CompletePasswordResetRequest.new instead')
  static CompletePasswordResetRequest create() =>
      CompletePasswordResetRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompletePasswordResetRequest._();
  @$core.override
  CompletePasswordResetRequest createEmptyInstance() =>
      CompletePasswordResetRequest._();
  @$core.pragma('dart2js:noInline')
  static CompletePasswordResetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompletePasswordResetRequest>(
          CompletePasswordResetRequest.$_createMessage);
  static CompletePasswordResetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get resetToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set resetToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResetToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearResetToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get newPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set newPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewPassword() => $_clearField(2);
}

class CompletePasswordResetResponse extends $pb.GeneratedMessage {
  factory CompletePasswordResetResponse({
    $core.String? username,
  }) {
    final result = CompletePasswordResetResponse._();
    if (username != null) result.username = username;
    return result;
  }

  CompletePasswordResetResponse._();

  factory CompletePasswordResetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompletePasswordResetResponse()..mergeFromBuffer(data, registry);
  factory CompletePasswordResetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompletePasswordResetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompletePasswordResetResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CompletePasswordResetResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompletePasswordResetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompletePasswordResetResponse copyWith(
          void Function(CompletePasswordResetResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CompletePasswordResetResponse))
          as CompletePasswordResetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompletePasswordResetResponse() / CompletePasswordResetResponse.new instead')
  static CompletePasswordResetResponse create() =>
      CompletePasswordResetResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompletePasswordResetResponse._();
  @$core.override
  CompletePasswordResetResponse createEmptyInstance() =>
      CompletePasswordResetResponse._();
  @$core.pragma('dart2js:noInline')
  static CompletePasswordResetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompletePasswordResetResponse>(
          CompletePasswordResetResponse.$_createMessage);
  static CompletePasswordResetResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

/// PasswordResetService lets people set a new password themselves:
///
///   - an administrator (users.reset_password) sends a link to the address
///     in the person's account data (SendPasswordResetLink); the link works
///     once, for an hour;
///   - on the login screen a person asks for a code by SMS to the mobile
///     number in their account data (StartSmsPasswordReset), types it in
///     (VerifySmsPasswordReset) and sets the password. Not for account 0,
///     people with role AAAdmin and accounts AdminAxis may not change
///     (domain administrators).
///
/// Both end in CompletePasswordReset with a reset token; the new password is
/// the person's own (no change at the next login). All methods but
/// SendPasswordResetLink need no session.
class PasswordResetServiceApi {
  final $pb.RpcClient _client;

  PasswordResetServiceApi(this._client);

  /// GetPasswordResetOptions tells which ways work now (for the login
  /// screen and the account details).
  $async.Future<GetPasswordResetOptionsResponse> getPasswordResetOptions(
          $pb.ClientContext? ctx, GetPasswordResetOptionsRequest request) =>
      _client.invoke<GetPasswordResetOptionsResponse>(
          ctx,
          'PasswordResetService',
          'GetPasswordResetOptions',
          request,
          GetPasswordResetOptionsResponse());

  /// SendPasswordResetLink e-mails a link to set a new password
  /// (users.reset_password; the same accounts as other changes).
  $async.Future<SendPasswordResetLinkResponse> sendPasswordResetLink(
          $pb.ClientContext? ctx, SendPasswordResetLinkRequest request) =>
      _client.invoke<SendPasswordResetLinkResponse>(ctx, 'PasswordResetService',
          'SendPasswordResetLink', request, SendPasswordResetLinkResponse());

  /// StartSmsPasswordReset sends a 6-digit code to the person's mobile
  /// number. The answer is the same whether or not the account exists or
  /// may use it, so it does not reveal accounts; the SMS goes out in the
  /// background.
  $async.Future<StartSmsPasswordResetResponse> startSmsPasswordReset(
          $pb.ClientContext? ctx, StartSmsPasswordResetRequest request) =>
      _client.invoke<StartSmsPasswordResetResponse>(ctx, 'PasswordResetService',
          'StartSmsPasswordReset', request, StartSmsPasswordResetResponse());

  /// VerifySmsPasswordReset exchanges the code for a reset token. A code
  /// works for 10 minutes and 5 tries.
  $async.Future<VerifySmsPasswordResetResponse> verifySmsPasswordReset(
          $pb.ClientContext? ctx, VerifySmsPasswordResetRequest request) =>
      _client.invoke<VerifySmsPasswordResetResponse>(
          ctx,
          'PasswordResetService',
          'VerifySmsPasswordReset',
          request,
          VerifySmsPasswordResetResponse());

  /// GetPasswordReset tells whose a reset token is (for the form opened
  /// from a link).
  $async.Future<GetPasswordResetResponse> getPasswordReset(
          $pb.ClientContext? ctx, GetPasswordResetRequest request) =>
      _client.invoke<GetPasswordResetResponse>(ctx, 'PasswordResetService',
          'GetPasswordReset', request, GetPasswordResetResponse());

  /// CompletePasswordReset sets the new password and uses up the token.
  $async.Future<CompletePasswordResetResponse> completePasswordReset(
          $pb.ClientContext? ctx, CompletePasswordResetRequest request) =>
      _client.invoke<CompletePasswordResetResponse>(ctx, 'PasswordResetService',
          'CompletePasswordReset', request, CompletePasswordResetResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
