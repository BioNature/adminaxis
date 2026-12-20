// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/sms.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// SmsGateway is how messages are sent: the script and its parameters.
class SmsGateway extends $pb.GeneratedMessage {
  factory SmsGateway({
    $core.String? scriptName,
    $core.String? scriptSha256,
    $core.String? address,
    $core.String? login,
    $core.bool? passwordSet,
    $core.String? configuredBy,
    $0.Timestamp? configureTime,
    $0.Timestamp? activateTime,
  }) {
    final result = SmsGateway._();
    if (scriptName != null) result.scriptName = scriptName;
    if (scriptSha256 != null) result.scriptSha256 = scriptSha256;
    if (address != null) result.address = address;
    if (login != null) result.login = login;
    if (passwordSet != null) result.passwordSet = passwordSet;
    if (configuredBy != null) result.configuredBy = configuredBy;
    if (configureTime != null) result.configureTime = configureTime;
    if (activateTime != null) result.activateTime = activateTime;
    return result;
  }

  SmsGateway._();

  factory SmsGateway.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsGateway()..mergeFromBuffer(data, registry);
  factory SmsGateway.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsGateway()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SmsGateway',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SmsGateway.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scriptName')
    ..aOS(2, _omitFieldNames ? '' : 'scriptSha256')
    ..aOS(3, _omitFieldNames ? '' : 'address')
    ..aOS(4, _omitFieldNames ? '' : 'login')
    ..aOB(5, _omitFieldNames ? '' : 'passwordSet')
    ..aOS(6, _omitFieldNames ? '' : 'configuredBy')
    ..aOM<$0.Timestamp>(7, _omitFieldNames ? '' : 'configureTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(8, _omitFieldNames ? '' : 'activateTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsGateway clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsGateway copyWith(void Function(SmsGateway) updates) =>
      super.copyWith((message) => updates(message as SmsGateway)) as SmsGateway;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SmsGateway() / SmsGateway.new instead')
  static SmsGateway create() => SmsGateway._();
  static $pb.GeneratedMessage $_createMessage() => SmsGateway._();
  @$core.override
  SmsGateway createEmptyInstance() => SmsGateway._();
  @$core.pragma('dart2js:noInline')
  static SmsGateway getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SmsGateway>(SmsGateway.$_createMessage);
  static SmsGateway? _defaultInstance;

  /// File name of the script, e.g. "send_sms.py".
  @$pb.TagNumber(1)
  $core.String get scriptName => $_getSZ(0);
  @$pb.TagNumber(1)
  set scriptName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScriptName() => $_has(0);
  @$pb.TagNumber(1)
  void clearScriptName() => $_clearField(1);

  /// SHA-256 of the script (hex), to tell versions apart.
  @$pb.TagNumber(2)
  $core.String get scriptSha256 => $_getSZ(1);
  @$pb.TagNumber(2)
  set scriptSha256($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasScriptSha256() => $_has(1);
  @$pb.TagNumber(2)
  void clearScriptSha256() => $_clearField(2);

  /// Gateway address given to the script (--address), e.g. a router's IP.
  @$pb.TagNumber(3)
  $core.String get address => $_getSZ(2);
  @$pb.TagNumber(3)
  set address($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearAddress() => $_clearField(3);

  /// Optional login for the gateway (SMS_LOGIN).
  @$pb.TagNumber(4)
  $core.String get login => $_getSZ(3);
  @$pb.TagNumber(4)
  set login($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLogin() => $_has(3);
  @$pb.TagNumber(4)
  void clearLogin() => $_clearField(4);

  /// Whether a password (SMS_PASSWORD) is stored. The password itself is
  /// never returned.
  @$pb.TagNumber(5)
  $core.bool get passwordSet => $_getBF(4);
  @$pb.TagNumber(5)
  set passwordSet($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPasswordSet() => $_has(4);
  @$pb.TagNumber(5)
  void clearPasswordSet() => $_clearField(5);

  /// Who started the setup, and when.
  @$pb.TagNumber(6)
  $core.String get configuredBy => $_getSZ(5);
  @$pb.TagNumber(6)
  set configuredBy($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasConfiguredBy() => $_has(5);
  @$pb.TagNumber(6)
  void clearConfiguredBy() => $_clearField(6);

  @$pb.TagNumber(7)
  $0.Timestamp get configureTime => $_getN(6);
  @$pb.TagNumber(7)
  set configureTime($0.Timestamp value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasConfigureTime() => $_has(6);
  @$pb.TagNumber(7)
  void clearConfigureTime() => $_clearField(7);
  @$pb.TagNumber(7)
  $0.Timestamp ensureConfigureTime() => $_ensure(6);

  /// When the code was confirmed (active setup only).
  @$pb.TagNumber(8)
  $0.Timestamp get activateTime => $_getN(7);
  @$pb.TagNumber(8)
  set activateTime($0.Timestamp value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasActivateTime() => $_has(7);
  @$pb.TagNumber(8)
  void clearActivateTime() => $_clearField(8);
  @$pb.TagNumber(8)
  $0.Timestamp ensureActivateTime() => $_ensure(7);
}

/// SmsPendingSetup is a setup whose test message was sent and which waits
/// for the code.
class SmsPendingSetup extends $pb.GeneratedMessage {
  factory SmsPendingSetup({
    SmsGateway? gateway,
    $core.String? testPhone,
    $0.Timestamp? expireTime,
    $core.int? attemptsLeft,
  }) {
    final result = SmsPendingSetup._();
    if (gateway != null) result.gateway = gateway;
    if (testPhone != null) result.testPhone = testPhone;
    if (expireTime != null) result.expireTime = expireTime;
    if (attemptsLeft != null) result.attemptsLeft = attemptsLeft;
    return result;
  }

  SmsPendingSetup._();

  factory SmsPendingSetup.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsPendingSetup()..mergeFromBuffer(data, registry);
  factory SmsPendingSetup.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsPendingSetup()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SmsPendingSetup',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SmsPendingSetup.$_createMessage)
    ..aOM<SmsGateway>(1, _omitFieldNames ? '' : 'gateway',
        subBuilder: SmsGateway.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'testPhone')
    ..aOM<$0.Timestamp>(3, _omitFieldNames ? '' : 'expireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'attemptsLeft')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsPendingSetup clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsPendingSetup copyWith(void Function(SmsPendingSetup) updates) =>
      super.copyWith((message) => updates(message as SmsPendingSetup))
          as SmsPendingSetup;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SmsPendingSetup() / SmsPendingSetup.new instead')
  static SmsPendingSetup create() => SmsPendingSetup._();
  static $pb.GeneratedMessage $_createMessage() => SmsPendingSetup._();
  @$core.override
  SmsPendingSetup createEmptyInstance() => SmsPendingSetup._();
  @$core.pragma('dart2js:noInline')
  static SmsPendingSetup getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SmsPendingSetup>(
          SmsPendingSetup.$_createMessage);
  static SmsPendingSetup? _defaultInstance;

  @$pb.TagNumber(1)
  SmsGateway get gateway => $_getN(0);
  @$pb.TagNumber(1)
  set gateway(SmsGateway value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGateway() => $_has(0);
  @$pb.TagNumber(1)
  void clearGateway() => $_clearField(1);
  @$pb.TagNumber(1)
  SmsGateway ensureGateway() => $_ensure(0);

  /// The number the test message went to.
  @$pb.TagNumber(2)
  $core.String get testPhone => $_getSZ(1);
  @$pb.TagNumber(2)
  set testPhone($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTestPhone() => $_has(1);
  @$pb.TagNumber(2)
  void clearTestPhone() => $_clearField(2);

  /// After this time the code is no longer accepted.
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

  /// Wrong codes still allowed.
  @$pb.TagNumber(4)
  $core.int get attemptsLeft => $_getIZ(3);
  @$pb.TagNumber(4)
  set attemptsLeft($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAttemptsLeft() => $_has(3);
  @$pb.TagNumber(4)
  void clearAttemptsLeft() => $_clearField(4);
}

class GetSmsStatusRequest extends $pb.GeneratedMessage {
  factory GetSmsStatusRequest() => GetSmsStatusRequest._();

  GetSmsStatusRequest._();

  factory GetSmsStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSmsStatusRequest()..mergeFromBuffer(data, registry);
  factory GetSmsStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSmsStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSmsStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetSmsStatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSmsStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSmsStatusRequest copyWith(void Function(GetSmsStatusRequest) updates) =>
      super.copyWith((message) => updates(message as GetSmsStatusRequest))
          as GetSmsStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetSmsStatusRequest() / GetSmsStatusRequest.new instead')
  static GetSmsStatusRequest create() => GetSmsStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSmsStatusRequest._();
  @$core.override
  GetSmsStatusRequest createEmptyInstance() => GetSmsStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSmsStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSmsStatusRequest>(
          GetSmsStatusRequest.$_createMessage);
  static GetSmsStatusRequest? _defaultInstance;
}

class GetSmsStatusResponse extends $pb.GeneratedMessage {
  factory GetSmsStatusResponse({
    $core.bool? active,
    SmsGateway? gateway,
    SmsPendingSetup? pending,
  }) {
    final result = GetSmsStatusResponse._();
    if (active != null) result.active = active;
    if (gateway != null) result.gateway = gateway;
    if (pending != null) result.pending = pending;
    return result;
  }

  GetSmsStatusResponse._();

  factory GetSmsStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSmsStatusResponse()..mergeFromBuffer(data, registry);
  factory GetSmsStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSmsStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSmsStatusResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetSmsStatusResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'active')
    ..aOM<SmsGateway>(2, _omitFieldNames ? '' : 'gateway',
        subBuilder: SmsGateway.$_createMessage)
    ..aOM<SmsPendingSetup>(3, _omitFieldNames ? '' : 'pending',
        subBuilder: SmsPendingSetup.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSmsStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSmsStatusResponse copyWith(void Function(GetSmsStatusResponse) updates) =>
      super.copyWith((message) => updates(message as GetSmsStatusResponse))
          as GetSmsStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSmsStatusResponse() / GetSmsStatusResponse.new instead')
  static GetSmsStatusResponse create() => GetSmsStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetSmsStatusResponse._();
  @$core.override
  GetSmsStatusResponse createEmptyInstance() => GetSmsStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static GetSmsStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSmsStatusResponse>(
          GetSmsStatusResponse.$_createMessage);
  static GetSmsStatusResponse? _defaultInstance;

  /// True when messages can be sent.
  @$pb.TagNumber(1)
  $core.bool get active => $_getBF(0);
  @$pb.TagNumber(1)
  set active($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActive() => $_has(0);
  @$pb.TagNumber(1)
  void clearActive() => $_clearField(1);

  /// The active setup; unset when the module was never initialized.
  @$pb.TagNumber(2)
  SmsGateway get gateway => $_getN(1);
  @$pb.TagNumber(2)
  set gateway(SmsGateway value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasGateway() => $_has(1);
  @$pb.TagNumber(2)
  void clearGateway() => $_clearField(2);
  @$pb.TagNumber(2)
  SmsGateway ensureGateway() => $_ensure(1);

  /// A setup waiting for its code (account 0 only).
  @$pb.TagNumber(3)
  SmsPendingSetup get pending => $_getN(2);
  @$pb.TagNumber(3)
  set pending(SmsPendingSetup value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPending() => $_has(2);
  @$pb.TagNumber(3)
  void clearPending() => $_clearField(3);
  @$pb.TagNumber(3)
  SmsPendingSetup ensurePending() => $_ensure(2);
}

class StartSmsSetupRequest extends $pb.GeneratedMessage {
  factory StartSmsSetupRequest({
    $core.List<$core.int>? script,
    $core.String? scriptName,
    $core.bool? keepScript,
    $core.String? address,
    $core.String? login,
    $core.String? password,
    $core.bool? keepPassword,
    $core.String? testPhone,
  }) {
    final result = StartSmsSetupRequest._();
    if (script != null) result.script = script;
    if (scriptName != null) result.scriptName = scriptName;
    if (keepScript != null) result.keepScript = keepScript;
    if (address != null) result.address = address;
    if (login != null) result.login = login;
    if (password != null) result.password = password;
    if (keepPassword != null) result.keepPassword = keepPassword;
    if (testPhone != null) result.testPhone = testPhone;
    return result;
  }

  StartSmsSetupRequest._();

  factory StartSmsSetupRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsSetupRequest()..mergeFromBuffer(data, registry);
  factory StartSmsSetupRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsSetupRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartSmsSetupRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: StartSmsSetupRequest.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'script', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'scriptName')
    ..aOB(3, _omitFieldNames ? '' : 'keepScript')
    ..aOS(4, _omitFieldNames ? '' : 'address')
    ..aOS(5, _omitFieldNames ? '' : 'login')
    ..aOS(6, _omitFieldNames ? '' : 'password')
    ..aOB(7, _omitFieldNames ? '' : 'keepPassword')
    ..aOS(8, _omitFieldNames ? '' : 'testPhone')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsSetupRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsSetupRequest copyWith(void Function(StartSmsSetupRequest) updates) =>
      super.copyWith((message) => updates(message as StartSmsSetupRequest))
          as StartSmsSetupRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartSmsSetupRequest() / StartSmsSetupRequest.new instead')
  static StartSmsSetupRequest create() => StartSmsSetupRequest._();
  static $pb.GeneratedMessage $_createMessage() => StartSmsSetupRequest._();
  @$core.override
  StartSmsSetupRequest createEmptyInstance() => StartSmsSetupRequest._();
  @$core.pragma('dart2js:noInline')
  static StartSmsSetupRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartSmsSetupRequest>(
          StartSmsSetupRequest.$_createMessage);
  static StartSmsSetupRequest? _defaultInstance;

  /// The script (a .py file, at most 256 KiB). Empty with keep_script: the
  /// script of the active setup.
  @$pb.TagNumber(1)
  $core.List<$core.int> get script => $_getN(0);
  @$pb.TagNumber(1)
  set script($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScript() => $_has(0);
  @$pb.TagNumber(1)
  void clearScript() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get scriptName => $_getSZ(1);
  @$pb.TagNumber(2)
  set scriptName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasScriptName() => $_has(1);
  @$pb.TagNumber(2)
  void clearScriptName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get keepScript => $_getBF(2);
  @$pb.TagNumber(3)
  set keepScript($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKeepScript() => $_has(2);
  @$pb.TagNumber(3)
  void clearKeepScript() => $_clearField(3);

  /// Gateway address, required.
  @$pb.TagNumber(4)
  $core.String get address => $_getSZ(3);
  @$pb.TagNumber(4)
  set address($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAddress() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddress() => $_clearField(4);

  /// Optional login and password for the gateway. With keep_password the
  /// password of the active setup is kept and password must be empty.
  @$pb.TagNumber(5)
  $core.String get login => $_getSZ(4);
  @$pb.TagNumber(5)
  set login($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLogin() => $_has(4);
  @$pb.TagNumber(5)
  void clearLogin() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get password => $_getSZ(5);
  @$pb.TagNumber(6)
  set password($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPassword() => $_has(5);
  @$pb.TagNumber(6)
  void clearPassword() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get keepPassword => $_getBF(6);
  @$pb.TagNumber(7)
  set keepPassword($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasKeepPassword() => $_has(6);
  @$pb.TagNumber(7)
  void clearKeepPassword() => $_clearField(7);

  /// The number the test message with the code goes to.
  @$pb.TagNumber(8)
  $core.String get testPhone => $_getSZ(7);
  @$pb.TagNumber(8)
  set testPhone($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTestPhone() => $_has(7);
  @$pb.TagNumber(8)
  void clearTestPhone() => $_clearField(8);
}

class StartSmsSetupResponse extends $pb.GeneratedMessage {
  factory StartSmsSetupResponse({
    SmsPendingSetup? pending,
  }) {
    final result = StartSmsSetupResponse._();
    if (pending != null) result.pending = pending;
    return result;
  }

  StartSmsSetupResponse._();

  factory StartSmsSetupResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsSetupResponse()..mergeFromBuffer(data, registry);
  factory StartSmsSetupResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartSmsSetupResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartSmsSetupResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: StartSmsSetupResponse.$_createMessage)
    ..aOM<SmsPendingSetup>(1, _omitFieldNames ? '' : 'pending',
        subBuilder: SmsPendingSetup.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsSetupResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartSmsSetupResponse copyWith(
          void Function(StartSmsSetupResponse) updates) =>
      super.copyWith((message) => updates(message as StartSmsSetupResponse))
          as StartSmsSetupResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartSmsSetupResponse() / StartSmsSetupResponse.new instead')
  static StartSmsSetupResponse create() => StartSmsSetupResponse._();
  static $pb.GeneratedMessage $_createMessage() => StartSmsSetupResponse._();
  @$core.override
  StartSmsSetupResponse createEmptyInstance() => StartSmsSetupResponse._();
  @$core.pragma('dart2js:noInline')
  static StartSmsSetupResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartSmsSetupResponse>(
          StartSmsSetupResponse.$_createMessage);
  static StartSmsSetupResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SmsPendingSetup get pending => $_getN(0);
  @$pb.TagNumber(1)
  set pending(SmsPendingSetup value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPending() => $_has(0);
  @$pb.TagNumber(1)
  void clearPending() => $_clearField(1);
  @$pb.TagNumber(1)
  SmsPendingSetup ensurePending() => $_ensure(0);
}

class ConfirmSmsSetupRequest extends $pb.GeneratedMessage {
  factory ConfirmSmsSetupRequest({
    $core.String? code,
  }) {
    final result = ConfirmSmsSetupRequest._();
    if (code != null) result.code = code;
    return result;
  }

  ConfirmSmsSetupRequest._();

  factory ConfirmSmsSetupRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSmsSetupRequest()..mergeFromBuffer(data, registry);
  factory ConfirmSmsSetupRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSmsSetupRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmSmsSetupRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfirmSmsSetupRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSmsSetupRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSmsSetupRequest copyWith(
          void Function(ConfirmSmsSetupRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmSmsSetupRequest))
          as ConfirmSmsSetupRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmSmsSetupRequest() / ConfirmSmsSetupRequest.new instead')
  static ConfirmSmsSetupRequest create() => ConfirmSmsSetupRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmSmsSetupRequest._();
  @$core.override
  ConfirmSmsSetupRequest createEmptyInstance() => ConfirmSmsSetupRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmSmsSetupRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmSmsSetupRequest>(
          ConfirmSmsSetupRequest.$_createMessage);
  static ConfirmSmsSetupRequest? _defaultInstance;

  /// The 6-digit code from the test message.
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class ConfirmSmsSetupResponse extends $pb.GeneratedMessage {
  factory ConfirmSmsSetupResponse({
    SmsGateway? gateway,
  }) {
    final result = ConfirmSmsSetupResponse._();
    if (gateway != null) result.gateway = gateway;
    return result;
  }

  ConfirmSmsSetupResponse._();

  factory ConfirmSmsSetupResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSmsSetupResponse()..mergeFromBuffer(data, registry);
  factory ConfirmSmsSetupResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmSmsSetupResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmSmsSetupResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfirmSmsSetupResponse.$_createMessage)
    ..aOM<SmsGateway>(1, _omitFieldNames ? '' : 'gateway',
        subBuilder: SmsGateway.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSmsSetupResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmSmsSetupResponse copyWith(
          void Function(ConfirmSmsSetupResponse) updates) =>
      super.copyWith((message) => updates(message as ConfirmSmsSetupResponse))
          as ConfirmSmsSetupResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmSmsSetupResponse() / ConfirmSmsSetupResponse.new instead')
  static ConfirmSmsSetupResponse create() => ConfirmSmsSetupResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmSmsSetupResponse._();
  @$core.override
  ConfirmSmsSetupResponse createEmptyInstance() => ConfirmSmsSetupResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmSmsSetupResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmSmsSetupResponse>(
          ConfirmSmsSetupResponse.$_createMessage);
  static ConfirmSmsSetupResponse? _defaultInstance;

  /// The setup that is now active.
  @$pb.TagNumber(1)
  SmsGateway get gateway => $_getN(0);
  @$pb.TagNumber(1)
  set gateway(SmsGateway value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGateway() => $_has(0);
  @$pb.TagNumber(1)
  void clearGateway() => $_clearField(1);
  @$pb.TagNumber(1)
  SmsGateway ensureGateway() => $_ensure(0);
}

class CancelSmsSetupRequest extends $pb.GeneratedMessage {
  factory CancelSmsSetupRequest() => CancelSmsSetupRequest._();

  CancelSmsSetupRequest._();

  factory CancelSmsSetupRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSmsSetupRequest()..mergeFromBuffer(data, registry);
  factory CancelSmsSetupRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSmsSetupRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelSmsSetupRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelSmsSetupRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSmsSetupRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSmsSetupRequest copyWith(
          void Function(CancelSmsSetupRequest) updates) =>
      super.copyWith((message) => updates(message as CancelSmsSetupRequest))
          as CancelSmsSetupRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelSmsSetupRequest() / CancelSmsSetupRequest.new instead')
  static CancelSmsSetupRequest create() => CancelSmsSetupRequest._();
  static $pb.GeneratedMessage $_createMessage() => CancelSmsSetupRequest._();
  @$core.override
  CancelSmsSetupRequest createEmptyInstance() => CancelSmsSetupRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelSmsSetupRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelSmsSetupRequest>(
          CancelSmsSetupRequest.$_createMessage);
  static CancelSmsSetupRequest? _defaultInstance;
}

class CancelSmsSetupResponse extends $pb.GeneratedMessage {
  factory CancelSmsSetupResponse() => CancelSmsSetupResponse._();

  CancelSmsSetupResponse._();

  factory CancelSmsSetupResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSmsSetupResponse()..mergeFromBuffer(data, registry);
  factory CancelSmsSetupResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSmsSetupResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelSmsSetupResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelSmsSetupResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSmsSetupResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSmsSetupResponse copyWith(
          void Function(CancelSmsSetupResponse) updates) =>
      super.copyWith((message) => updates(message as CancelSmsSetupResponse))
          as CancelSmsSetupResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelSmsSetupResponse() / CancelSmsSetupResponse.new instead')
  static CancelSmsSetupResponse create() => CancelSmsSetupResponse._();
  static $pb.GeneratedMessage $_createMessage() => CancelSmsSetupResponse._();
  @$core.override
  CancelSmsSetupResponse createEmptyInstance() => CancelSmsSetupResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelSmsSetupResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelSmsSetupResponse>(
          CancelSmsSetupResponse.$_createMessage);
  static CancelSmsSetupResponse? _defaultInstance;
}

/// SmsContact is an account with a mobile number.
class SmsContact extends $pb.GeneratedMessage {
  factory SmsContact({
    $core.String? username,
    $core.String? displayName,
    $core.String? mobile,
  }) {
    final result = SmsContact._();
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (mobile != null) result.mobile = mobile;
    return result;
  }

  SmsContact._();

  factory SmsContact.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsContact()..mergeFromBuffer(data, registry);
  factory SmsContact.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsContact()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SmsContact',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SmsContact.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOS(3, _omitFieldNames ? '' : 'mobile')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsContact clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsContact copyWith(void Function(SmsContact) updates) =>
      super.copyWith((message) => updates(message as SmsContact)) as SmsContact;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SmsContact() / SmsContact.new instead')
  static SmsContact create() => SmsContact._();
  static $pb.GeneratedMessage $_createMessage() => SmsContact._();
  @$core.override
  SmsContact createEmptyInstance() => SmsContact._();
  @$core.pragma('dart2js:noInline')
  static SmsContact getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SmsContact>(SmsContact.$_createMessage);
  static SmsContact? _defaultInstance;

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

  /// The number as stored in the directory, e.g. "+48 500 100 200".
  @$pb.TagNumber(3)
  $core.String get mobile => $_getSZ(2);
  @$pb.TagNumber(3)
  set mobile($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMobile() => $_has(2);
  @$pb.TagNumber(3)
  void clearMobile() => $_clearField(3);
}

class ListSmsContactsRequest extends $pb.GeneratedMessage {
  factory ListSmsContactsRequest() => ListSmsContactsRequest._();

  ListSmsContactsRequest._();

  factory ListSmsContactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSmsContactsRequest()..mergeFromBuffer(data, registry);
  factory ListSmsContactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSmsContactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSmsContactsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListSmsContactsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSmsContactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSmsContactsRequest copyWith(
          void Function(ListSmsContactsRequest) updates) =>
      super.copyWith((message) => updates(message as ListSmsContactsRequest))
          as ListSmsContactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSmsContactsRequest() / ListSmsContactsRequest.new instead')
  static ListSmsContactsRequest create() => ListSmsContactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSmsContactsRequest._();
  @$core.override
  ListSmsContactsRequest createEmptyInstance() => ListSmsContactsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSmsContactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSmsContactsRequest>(
          ListSmsContactsRequest.$_createMessage);
  static ListSmsContactsRequest? _defaultInstance;
}

class ListSmsContactsResponse extends $pb.GeneratedMessage {
  factory ListSmsContactsResponse({
    $core.Iterable<SmsContact>? contacts,
  }) {
    final result = ListSmsContactsResponse._();
    if (contacts != null) result.contacts.addAll(contacts);
    return result;
  }

  ListSmsContactsResponse._();

  factory ListSmsContactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSmsContactsResponse()..mergeFromBuffer(data, registry);
  factory ListSmsContactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSmsContactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSmsContactsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListSmsContactsResponse.$_createMessage)
    ..pPM<SmsContact>(1, _omitFieldNames ? '' : 'contacts',
        subBuilder: SmsContact.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSmsContactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSmsContactsResponse copyWith(
          void Function(ListSmsContactsResponse) updates) =>
      super.copyWith((message) => updates(message as ListSmsContactsResponse))
          as ListSmsContactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSmsContactsResponse() / ListSmsContactsResponse.new instead')
  static ListSmsContactsResponse create() => ListSmsContactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListSmsContactsResponse._();
  @$core.override
  ListSmsContactsResponse createEmptyInstance() => ListSmsContactsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSmsContactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSmsContactsResponse>(
          ListSmsContactsResponse.$_createMessage);
  static ListSmsContactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SmsContact> get contacts => $_getList(0);
}

enum SmsRecipient_Target { username, phone, notSet }

/// SmsRecipient is either an account (its mobile number from the directory)
/// or a typed number.
class SmsRecipient extends $pb.GeneratedMessage {
  factory SmsRecipient({
    $core.String? username,
    $core.String? phone,
  }) {
    final result = SmsRecipient._();
    if (username != null) result.username = username;
    if (phone != null) result.phone = phone;
    return result;
  }

  SmsRecipient._();

  factory SmsRecipient.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsRecipient()..mergeFromBuffer(data, registry);
  factory SmsRecipient.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsRecipient()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SmsRecipient_Target>
      _SmsRecipient_TargetByTag = {
    1: SmsRecipient_Target.username,
    2: SmsRecipient_Target.phone,
    0: SmsRecipient_Target.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SmsRecipient',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SmsRecipient.$_createMessage)
    ..oo(0, [1, 2])
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'phone')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsRecipient clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsRecipient copyWith(void Function(SmsRecipient) updates) =>
      super.copyWith((message) => updates(message as SmsRecipient))
          as SmsRecipient;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SmsRecipient() / SmsRecipient.new instead')
  static SmsRecipient create() => SmsRecipient._();
  static $pb.GeneratedMessage $_createMessage() => SmsRecipient._();
  @$core.override
  SmsRecipient createEmptyInstance() => SmsRecipient._();
  @$core.pragma('dart2js:noInline')
  static SmsRecipient getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SmsRecipient>(
          SmsRecipient.$_createMessage);
  static SmsRecipient? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SmsRecipient_Target whichTarget() =>
      _SmsRecipient_TargetByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearTarget() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get phone => $_getSZ(1);
  @$pb.TagNumber(2)
  set phone($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPhone() => $_has(1);
  @$pb.TagNumber(2)
  void clearPhone() => $_clearField(2);
}

class SendSmsRequest extends $pb.GeneratedMessage {
  factory SendSmsRequest({
    $core.String? message,
    $core.Iterable<SmsRecipient>? recipients,
  }) {
    final result = SendSmsRequest._();
    if (message != null) result.message = message;
    if (recipients != null) result.recipients.addAll(recipients);
    return result;
  }

  SendSmsRequest._();

  factory SendSmsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendSmsRequest()..mergeFromBuffer(data, registry);
  factory SendSmsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendSmsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendSmsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendSmsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'message')
    ..pPM<SmsRecipient>(2, _omitFieldNames ? '' : 'recipients',
        subBuilder: SmsRecipient.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendSmsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendSmsRequest copyWith(void Function(SendSmsRequest) updates) =>
      super.copyWith((message) => updates(message as SendSmsRequest))
          as SendSmsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendSmsRequest() / SendSmsRequest.new instead')
  static SendSmsRequest create() => SendSmsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendSmsRequest._();
  @$core.override
  SendSmsRequest createEmptyInstance() => SendSmsRequest._();
  @$core.pragma('dart2js:noInline')
  static SendSmsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendSmsRequest>(
          SendSmsRequest.$_createMessage);
  static SendSmsRequest? _defaultInstance;

  /// The text, at most 480 characters.
  @$pb.TagNumber(1)
  $core.String get message => $_getSZ(0);
  @$pb.TagNumber(1)
  set message($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);

  /// At most 30 recipients; the same number is sent to once.
  @$pb.TagNumber(2)
  $pb.PbList<SmsRecipient> get recipients => $_getList(1);
}

class SendSmsResponse extends $pb.GeneratedMessage {
  factory SendSmsResponse({
    SentSms? sms,
  }) {
    final result = SendSmsResponse._();
    if (sms != null) result.sms = sms;
    return result;
  }

  SendSmsResponse._();

  factory SendSmsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendSmsResponse()..mergeFromBuffer(data, registry);
  factory SendSmsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendSmsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendSmsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendSmsResponse.$_createMessage)
    ..aOM<SentSms>(1, _omitFieldNames ? '' : 'sms',
        subBuilder: SentSms.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendSmsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendSmsResponse copyWith(void Function(SendSmsResponse) updates) =>
      super.copyWith((message) => updates(message as SendSmsResponse))
          as SendSmsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendSmsResponse() / SendSmsResponse.new instead')
  static SendSmsResponse create() => SendSmsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendSmsResponse._();
  @$core.override
  SendSmsResponse createEmptyInstance() => SendSmsResponse._();
  @$core.pragma('dart2js:noInline')
  static SendSmsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendSmsResponse>(
          SendSmsResponse.$_createMessage);
  static SendSmsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SentSms get sms => $_getN(0);
  @$pb.TagNumber(1)
  set sms(SentSms value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSms() => $_has(0);
  @$pb.TagNumber(1)
  void clearSms() => $_clearField(1);
  @$pb.TagNumber(1)
  SentSms ensureSms() => $_ensure(0);
}

/// SmsDelivery is the result for one number.
class SmsDelivery extends $pb.GeneratedMessage {
  factory SmsDelivery({
    $core.String? phone,
    $core.String? username,
    $core.String? displayName,
    $core.bool? sent,
    $core.String? error,
  }) {
    final result = SmsDelivery._();
    if (phone != null) result.phone = phone;
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (sent != null) result.sent = sent;
    if (error != null) result.error = error;
    return result;
  }

  SmsDelivery._();

  factory SmsDelivery.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsDelivery()..mergeFromBuffer(data, registry);
  factory SmsDelivery.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SmsDelivery()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SmsDelivery',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SmsDelivery.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'phone')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'displayName')
    ..aOB(4, _omitFieldNames ? '' : 'sent')
    ..aOS(5, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsDelivery clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SmsDelivery copyWith(void Function(SmsDelivery) updates) =>
      super.copyWith((message) => updates(message as SmsDelivery))
          as SmsDelivery;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SmsDelivery() / SmsDelivery.new instead')
  static SmsDelivery create() => SmsDelivery._();
  static $pb.GeneratedMessage $_createMessage() => SmsDelivery._();
  @$core.override
  SmsDelivery createEmptyInstance() => SmsDelivery._();
  @$core.pragma('dart2js:noInline')
  static SmsDelivery getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SmsDelivery>(
          SmsDelivery.$_createMessage);
  static SmsDelivery? _defaultInstance;

  /// The number the script got, e.g. "+48500100200".
  @$pb.TagNumber(1)
  $core.String get phone => $_getSZ(0);
  @$pb.TagNumber(1)
  set phone($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPhone() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhone() => $_clearField(1);

  /// The account it belongs to, when chosen from the contacts.
  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get displayName => $_getSZ(2);
  @$pb.TagNumber(3)
  set displayName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDisplayName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDisplayName() => $_clearField(3);

  /// True when the script reported the message as sent.
  @$pb.TagNumber(4)
  $core.bool get sent => $_getBF(3);
  @$pb.TagNumber(4)
  set sent($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSent() => $_has(3);
  @$pb.TagNumber(4)
  void clearSent() => $_clearField(4);

  /// Why it was not sent (from the script or AdminAxis).
  @$pb.TagNumber(5)
  $core.String get error => $_getSZ(4);
  @$pb.TagNumber(5)
  set error($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasError() => $_has(4);
  @$pb.TagNumber(5)
  void clearError() => $_clearField(5);
}

/// SentSms is one message in the history.
class SentSms extends $pb.GeneratedMessage {
  factory SentSms({
    $fixnum.Int64? id,
    $0.Timestamp? sendTime,
    $core.String? sender,
    $core.String? message,
    $core.Iterable<SmsDelivery>? deliveries,
  }) {
    final result = SentSms._();
    if (id != null) result.id = id;
    if (sendTime != null) result.sendTime = sendTime;
    if (sender != null) result.sender = sender;
    if (message != null) result.message = message;
    if (deliveries != null) result.deliveries.addAll(deliveries);
    return result;
  }

  SentSms._();

  factory SentSms.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SentSms()..mergeFromBuffer(data, registry);
  factory SentSms.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SentSms()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SentSms',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SentSms.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'sendTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'sender')
    ..aOS(4, _omitFieldNames ? '' : 'message')
    ..pPM<SmsDelivery>(5, _omitFieldNames ? '' : 'deliveries',
        subBuilder: SmsDelivery.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SentSms clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SentSms copyWith(void Function(SentSms) updates) =>
      super.copyWith((message) => updates(message as SentSms)) as SentSms;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SentSms() / SentSms.new instead')
  static SentSms create() => SentSms._();
  static $pb.GeneratedMessage $_createMessage() => SentSms._();
  @$core.override
  SentSms createEmptyInstance() => SentSms._();
  @$core.pragma('dart2js:noInline')
  static SentSms getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SentSms>(SentSms.$_createMessage);
  static SentSms? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Timestamp get sendTime => $_getN(1);
  @$pb.TagNumber(2)
  set sendTime($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSendTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearSendTime() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureSendTime() => $_ensure(1);

  /// Login of the person who sent it.
  @$pb.TagNumber(3)
  $core.String get sender => $_getSZ(2);
  @$pb.TagNumber(3)
  set sender($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSender() => $_has(2);
  @$pb.TagNumber(3)
  void clearSender() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get message => $_getSZ(3);
  @$pb.TagNumber(4)
  set message($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearMessage() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<SmsDelivery> get deliveries => $_getList(4);
}

class ListSentSmsRequest extends $pb.GeneratedMessage {
  factory ListSentSmsRequest({
    $core.int? pageSize,
    $fixnum.Int64? beforeId,
  }) {
    final result = ListSentSmsRequest._();
    if (pageSize != null) result.pageSize = pageSize;
    if (beforeId != null) result.beforeId = beforeId;
    return result;
  }

  ListSentSmsRequest._();

  factory ListSentSmsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSentSmsRequest()..mergeFromBuffer(data, registry);
  factory ListSentSmsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSentSmsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSentSmsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListSentSmsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'pageSize')
    ..aInt64(2, _omitFieldNames ? '' : 'beforeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSentSmsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSentSmsRequest copyWith(void Function(ListSentSmsRequest) updates) =>
      super.copyWith((message) => updates(message as ListSentSmsRequest))
          as ListSentSmsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListSentSmsRequest() / ListSentSmsRequest.new instead')
  static ListSentSmsRequest create() => ListSentSmsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSentSmsRequest._();
  @$core.override
  ListSentSmsRequest createEmptyInstance() => ListSentSmsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSentSmsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSentSmsRequest>(
          ListSentSmsRequest.$_createMessage);
  static ListSentSmsRequest? _defaultInstance;

  /// At most this many messages (default 50, at most 200).
  @$pb.TagNumber(1)
  $core.int get pageSize => $_getIZ(0);
  @$pb.TagNumber(1)
  set pageSize($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPageSize() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageSize() => $_clearField(1);

  /// Only messages older than this id (next_before_id of the previous page).
  @$pb.TagNumber(2)
  $fixnum.Int64 get beforeId => $_getI64(1);
  @$pb.TagNumber(2)
  set beforeId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBeforeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearBeforeId() => $_clearField(2);
}

class ListSentSmsResponse extends $pb.GeneratedMessage {
  factory ListSentSmsResponse({
    $core.Iterable<SentSms>? messages,
    $fixnum.Int64? nextBeforeId,
  }) {
    final result = ListSentSmsResponse._();
    if (messages != null) result.messages.addAll(messages);
    if (nextBeforeId != null) result.nextBeforeId = nextBeforeId;
    return result;
  }

  ListSentSmsResponse._();

  factory ListSentSmsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSentSmsResponse()..mergeFromBuffer(data, registry);
  factory ListSentSmsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSentSmsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSentSmsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListSentSmsResponse.$_createMessage)
    ..pPM<SentSms>(1, _omitFieldNames ? '' : 'messages',
        subBuilder: SentSms.$_createMessage)
    ..aInt64(2, _omitFieldNames ? '' : 'nextBeforeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSentSmsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSentSmsResponse copyWith(void Function(ListSentSmsResponse) updates) =>
      super.copyWith((message) => updates(message as ListSentSmsResponse))
          as ListSentSmsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListSentSmsResponse() / ListSentSmsResponse.new instead')
  static ListSentSmsResponse create() => ListSentSmsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListSentSmsResponse._();
  @$core.override
  ListSentSmsResponse createEmptyInstance() => ListSentSmsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSentSmsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSentSmsResponse>(
          ListSentSmsResponse.$_createMessage);
  static ListSentSmsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SentSms> get messages => $_getList(0);

  /// Set when there are older messages: pass it as before_id.
  @$pb.TagNumber(2)
  $fixnum.Int64 get nextBeforeId => $_getI64(1);
  @$pb.TagNumber(2)
  set nextBeforeId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextBeforeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextBeforeId() => $_clearField(2);
}

/// SmsService is the SMS module: text messages sent through a gateway (an
/// LTE router, an Internet SMS service…) by a Python script that follows the
/// AdminAxis SMS script standard (sms/README.md in the repository).
///
/// The module is initialized by account 0 only: the script, the gateway
/// address and its optional login and password are given, a test message
/// with a code goes to a phone number, and the module works only after that
/// code is typed in (ConfirmSmsSetup). Sending needs the sms.send
/// permission, the history sms.history.
class SmsServiceApi {
  final $pb.RpcClient _client;

  SmsServiceApi(this._client);

  /// GetSmsStatus tells whether the module works and how it is set up (never
  /// the password). Anyone with an SMS permission may ask; the pending
  /// initialization is shown to account 0 only.
  $async.Future<GetSmsStatusResponse> getSmsStatus(
          $pb.ClientContext? ctx, GetSmsStatusRequest request) =>
      _client.invoke<GetSmsStatusResponse>(
          ctx, 'SmsService', 'GetSmsStatus', request, GetSmsStatusResponse());

  /// StartSmsSetup runs the script with a test message containing a 6-digit
  /// code. When the script reports the message as sent, the setup waits for
  /// the code (ConfirmSmsSetup); an active setup keeps working until then.
  /// Account 0 only.
  $async.Future<StartSmsSetupResponse> startSmsSetup(
          $pb.ClientContext? ctx, StartSmsSetupRequest request) =>
      _client.invoke<StartSmsSetupResponse>(
          ctx, 'SmsService', 'StartSmsSetup', request, StartSmsSetupResponse());

  /// ConfirmSmsSetup activates the pending setup when the code matches.
  /// Account 0 only.
  $async.Future<ConfirmSmsSetupResponse> confirmSmsSetup(
          $pb.ClientContext? ctx, ConfirmSmsSetupRequest request) =>
      _client.invoke<ConfirmSmsSetupResponse>(ctx, 'SmsService',
          'ConfirmSmsSetup', request, ConfirmSmsSetupResponse());

  /// CancelSmsSetup drops the pending setup. Account 0 only.
  $async.Future<CancelSmsSetupResponse> cancelSmsSetup(
          $pb.ClientContext? ctx, CancelSmsSetupRequest request) =>
      _client.invoke<CancelSmsSetupResponse>(ctx, 'SmsService',
          'CancelSmsSetup', request, CancelSmsSetupResponse());

  /// ListSmsContacts lists the accounts that have a mobile number, to choose
  /// recipients from (sms.send).
  $async.Future<ListSmsContactsResponse> listSmsContacts(
          $pb.ClientContext? ctx, ListSmsContactsRequest request) =>
      _client.invoke<ListSmsContactsResponse>(ctx, 'SmsService',
          'ListSmsContacts', request, ListSmsContactsResponse());

  /// SendSms sends one message to accounts and typed numbers (sms.send). It
  /// returns when the script has finished; the result of every number is in
  /// the answer and in the history.
  $async.Future<SendSmsResponse> sendSms(
          $pb.ClientContext? ctx, SendSmsRequest request) =>
      _client.invoke<SendSmsResponse>(
          ctx, 'SmsService', 'SendSms', request, SendSmsResponse());

  /// ListSentSms returns the history of sent messages, newest first
  /// (sms.history).
  $async.Future<ListSentSmsResponse> listSentSms(
          $pb.ClientContext? ctx, ListSentSmsRequest request) =>
      _client.invoke<ListSentSmsResponse>(
          ctx, 'SmsService', 'ListSentSms', request, ListSentSmsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
