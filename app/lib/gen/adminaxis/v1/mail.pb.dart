// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/mail.proto.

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

import 'mail.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'mail.pbenum.dart';

class MailSettings extends $pb.GeneratedMessage {
  factory MailSettings({
    $core.String? host,
    $core.int? port,
    MailSecurity? security,
    $core.String? username,
    $core.bool? passwordSet,
    $core.String? fromAddress,
    $core.String? fromName,
    $core.String? panelUrl,
    $core.String? configuredBy,
    $0.Timestamp? configureTime,
  }) {
    final result = MailSettings._();
    if (host != null) result.host = host;
    if (port != null) result.port = port;
    if (security != null) result.security = security;
    if (username != null) result.username = username;
    if (passwordSet != null) result.passwordSet = passwordSet;
    if (fromAddress != null) result.fromAddress = fromAddress;
    if (fromName != null) result.fromName = fromName;
    if (panelUrl != null) result.panelUrl = panelUrl;
    if (configuredBy != null) result.configuredBy = configuredBy;
    if (configureTime != null) result.configureTime = configureTime;
    return result;
  }

  MailSettings._();

  factory MailSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MailSettings()..mergeFromBuffer(data, registry);
  factory MailSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MailSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MailSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: MailSettings.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'host')
    ..aI(2, _omitFieldNames ? '' : 'port')
    ..aE<MailSecurity>(3, _omitFieldNames ? '' : 'security',
        enumValues: MailSecurity.values)
    ..aOS(4, _omitFieldNames ? '' : 'username')
    ..aOB(5, _omitFieldNames ? '' : 'passwordSet')
    ..aOS(6, _omitFieldNames ? '' : 'fromAddress')
    ..aOS(7, _omitFieldNames ? '' : 'fromName')
    ..aOS(8, _omitFieldNames ? '' : 'panelUrl')
    ..aOS(9, _omitFieldNames ? '' : 'configuredBy')
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'configureTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MailSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MailSettings copyWith(void Function(MailSettings) updates) =>
      super.copyWith((message) => updates(message as MailSettings))
          as MailSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MailSettings() / MailSettings.new instead')
  static MailSettings create() => MailSettings._();
  static $pb.GeneratedMessage $_createMessage() => MailSettings._();
  @$core.override
  MailSettings createEmptyInstance() => MailSettings._();
  @$core.pragma('dart2js:noInline')
  static MailSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MailSettings>(
          MailSettings.$_createMessage);
  static MailSettings? _defaultInstance;

  /// SMTP server name or address.
  @$pb.TagNumber(1)
  $core.String get host => $_getSZ(0);
  @$pb.TagNumber(1)
  set host($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHost() => $_has(0);
  @$pb.TagNumber(1)
  void clearHost() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get port => $_getIZ(1);
  @$pb.TagNumber(2)
  set port($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPort() => $_has(1);
  @$pb.TagNumber(2)
  void clearPort() => $_clearField(2);

  @$pb.TagNumber(3)
  MailSecurity get security => $_getN(2);
  @$pb.TagNumber(3)
  set security(MailSecurity value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSecurity() => $_has(2);
  @$pb.TagNumber(3)
  void clearSecurity() => $_clearField(3);

  /// Login to the SMTP server; empty: no login.
  @$pb.TagNumber(4)
  $core.String get username => $_getSZ(3);
  @$pb.TagNumber(4)
  set username($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearUsername() => $_clearField(4);

  /// Output only. A password is saved.
  @$pb.TagNumber(5)
  $core.bool get passwordSet => $_getBF(4);
  @$pb.TagNumber(5)
  set passwordSet($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPasswordSet() => $_has(4);
  @$pb.TagNumber(5)
  void clearPasswordSet() => $_clearField(5);

  /// Sender address, e.g. adminaxis@firma.pl.
  @$pb.TagNumber(6)
  $core.String get fromAddress => $_getSZ(5);
  @$pb.TagNumber(6)
  set fromAddress($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFromAddress() => $_has(5);
  @$pb.TagNumber(6)
  void clearFromAddress() => $_clearField(6);

  /// Sender name shown by mail programs, e.g. "AdminAxis".
  @$pb.TagNumber(7)
  $core.String get fromName => $_getSZ(6);
  @$pb.TagNumber(7)
  set fromName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFromName() => $_has(6);
  @$pb.TagNumber(7)
  void clearFromName() => $_clearField(7);

  /// The panel address used in links, e.g. https://adminaxis.firma.lan:8443
  /// (the people must be able to open it).
  @$pb.TagNumber(8)
  $core.String get panelUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set panelUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPanelUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearPanelUrl() => $_clearField(8);

  /// Output only.
  @$pb.TagNumber(9)
  $core.String get configuredBy => $_getSZ(8);
  @$pb.TagNumber(9)
  set configuredBy($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasConfiguredBy() => $_has(8);
  @$pb.TagNumber(9)
  void clearConfiguredBy() => $_clearField(9);

  /// Output only.
  @$pb.TagNumber(10)
  $0.Timestamp get configureTime => $_getN(9);
  @$pb.TagNumber(10)
  set configureTime($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasConfigureTime() => $_has(9);
  @$pb.TagNumber(10)
  void clearConfigureTime() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureConfigureTime() => $_ensure(9);
}

class GetMailSettingsRequest extends $pb.GeneratedMessage {
  factory GetMailSettingsRequest() => GetMailSettingsRequest._();

  GetMailSettingsRequest._();

  factory GetMailSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMailSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetMailSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMailSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMailSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetMailSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMailSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMailSettingsRequest copyWith(
          void Function(GetMailSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as GetMailSettingsRequest))
          as GetMailSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetMailSettingsRequest() / GetMailSettingsRequest.new instead')
  static GetMailSettingsRequest create() => GetMailSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetMailSettingsRequest._();
  @$core.override
  GetMailSettingsRequest createEmptyInstance() => GetMailSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMailSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMailSettingsRequest>(
          GetMailSettingsRequest.$_createMessage);
  static GetMailSettingsRequest? _defaultInstance;
}

class GetMailSettingsResponse extends $pb.GeneratedMessage {
  factory GetMailSettingsResponse({
    $core.bool? configured,
    MailSettings? settings,
  }) {
    final result = GetMailSettingsResponse._();
    if (configured != null) result.configured = configured;
    if (settings != null) result.settings = settings;
    return result;
  }

  GetMailSettingsResponse._();

  factory GetMailSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMailSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetMailSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMailSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMailSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetMailSettingsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'configured')
    ..aOM<MailSettings>(2, _omitFieldNames ? '' : 'settings',
        subBuilder: MailSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMailSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMailSettingsResponse copyWith(
          void Function(GetMailSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as GetMailSettingsResponse))
          as GetMailSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetMailSettingsResponse() / GetMailSettingsResponse.new instead')
  static GetMailSettingsResponse create() => GetMailSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetMailSettingsResponse._();
  @$core.override
  GetMailSettingsResponse createEmptyInstance() => GetMailSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetMailSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMailSettingsResponse>(
          GetMailSettingsResponse.$_createMessage);
  static GetMailSettingsResponse? _defaultInstance;

  /// Settings have been saved.
  @$pb.TagNumber(1)
  $core.bool get configured => $_getBF(0);
  @$pb.TagNumber(1)
  set configured($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfigured() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfigured() => $_clearField(1);

  @$pb.TagNumber(2)
  MailSettings get settings => $_getN(1);
  @$pb.TagNumber(2)
  set settings(MailSettings value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSettings() => $_has(1);
  @$pb.TagNumber(2)
  void clearSettings() => $_clearField(2);
  @$pb.TagNumber(2)
  MailSettings ensureSettings() => $_ensure(1);
}

class UpdateMailSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateMailSettingsRequest({
    MailSettings? settings,
    $core.String? password,
    $core.bool? keepPassword,
  }) {
    final result = UpdateMailSettingsRequest._();
    if (settings != null) result.settings = settings;
    if (password != null) result.password = password;
    if (keepPassword != null) result.keepPassword = keepPassword;
    return result;
  }

  UpdateMailSettingsRequest._();

  factory UpdateMailSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMailSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateMailSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMailSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMailSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateMailSettingsRequest.$_createMessage)
    ..aOM<MailSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: MailSettings.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOB(3, _omitFieldNames ? '' : 'keepPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMailSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMailSettingsRequest copyWith(
          void Function(UpdateMailSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateMailSettingsRequest))
          as UpdateMailSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateMailSettingsRequest() / UpdateMailSettingsRequest.new instead')
  static UpdateMailSettingsRequest create() => UpdateMailSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateMailSettingsRequest._();
  @$core.override
  UpdateMailSettingsRequest createEmptyInstance() =>
      UpdateMailSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateMailSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMailSettingsRequest>(
          UpdateMailSettingsRequest.$_createMessage);
  static UpdateMailSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  MailSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(MailSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  MailSettings ensureSettings() => $_ensure(0);

  /// The SMTP password; empty with keep_password keeps the saved one.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get keepPassword => $_getBF(2);
  @$pb.TagNumber(3)
  set keepPassword($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKeepPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearKeepPassword() => $_clearField(3);
}

class UpdateMailSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateMailSettingsResponse({
    MailSettings? settings,
  }) {
    final result = UpdateMailSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateMailSettingsResponse._();

  factory UpdateMailSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMailSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateMailSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMailSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMailSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateMailSettingsResponse.$_createMessage)
    ..aOM<MailSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: MailSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMailSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMailSettingsResponse copyWith(
          void Function(UpdateMailSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateMailSettingsResponse))
          as UpdateMailSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateMailSettingsResponse() / UpdateMailSettingsResponse.new instead')
  static UpdateMailSettingsResponse create() => UpdateMailSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateMailSettingsResponse._();
  @$core.override
  UpdateMailSettingsResponse createEmptyInstance() =>
      UpdateMailSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateMailSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMailSettingsResponse>(
          UpdateMailSettingsResponse.$_createMessage);
  static UpdateMailSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MailSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(MailSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  MailSettings ensureSettings() => $_ensure(0);
}

class SendTestMailRequest extends $pb.GeneratedMessage {
  factory SendTestMailRequest({
    $core.String? to,
  }) {
    final result = SendTestMailRequest._();
    if (to != null) result.to = to;
    return result;
  }

  SendTestMailRequest._();

  factory SendTestMailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTestMailRequest()..mergeFromBuffer(data, registry);
  factory SendTestMailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTestMailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendTestMailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendTestMailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'to')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTestMailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTestMailRequest copyWith(void Function(SendTestMailRequest) updates) =>
      super.copyWith((message) => updates(message as SendTestMailRequest))
          as SendTestMailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SendTestMailRequest() / SendTestMailRequest.new instead')
  static SendTestMailRequest create() => SendTestMailRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendTestMailRequest._();
  @$core.override
  SendTestMailRequest createEmptyInstance() => SendTestMailRequest._();
  @$core.pragma('dart2js:noInline')
  static SendTestMailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendTestMailRequest>(
          SendTestMailRequest.$_createMessage);
  static SendTestMailRequest? _defaultInstance;

  /// Recipient address.
  @$pb.TagNumber(1)
  $core.String get to => $_getSZ(0);
  @$pb.TagNumber(1)
  set to($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTo() => $_has(0);
  @$pb.TagNumber(1)
  void clearTo() => $_clearField(1);
}

class SendTestMailResponse extends $pb.GeneratedMessage {
  factory SendTestMailResponse() => SendTestMailResponse._();

  SendTestMailResponse._();

  factory SendTestMailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTestMailResponse()..mergeFromBuffer(data, registry);
  factory SendTestMailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTestMailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendTestMailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: SendTestMailResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTestMailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTestMailResponse copyWith(void Function(SendTestMailResponse) updates) =>
      super.copyWith((message) => updates(message as SendTestMailResponse))
          as SendTestMailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendTestMailResponse() / SendTestMailResponse.new instead')
  static SendTestMailResponse create() => SendTestMailResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendTestMailResponse._();
  @$core.override
  SendTestMailResponse createEmptyInstance() => SendTestMailResponse._();
  @$core.pragma('dart2js:noInline')
  static SendTestMailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendTestMailResponse>(
          SendTestMailResponse.$_createMessage);
  static SendTestMailResponse? _defaultInstance;
}

/// MailService is the outgoing mail of AdminAxis: the company's SMTP server
/// through which it sends e-mails (links to set a new password). Account 0
/// only.
class MailServiceApi {
  final $pb.RpcClient _client;

  MailServiceApi(this._client);

  /// GetMailSettings returns the settings (never the password).
  $async.Future<GetMailSettingsResponse> getMailSettings(
          $pb.ClientContext? ctx, GetMailSettingsRequest request) =>
      _client.invoke<GetMailSettingsResponse>(ctx, 'MailService',
          'GetMailSettings', request, GetMailSettingsResponse());

  /// UpdateMailSettings saves the settings after connecting to the server
  /// and logging in (nothing is sent): a server that cannot be reached or a
  /// wrong password is reported and nothing is saved.
  $async.Future<UpdateMailSettingsResponse> updateMailSettings(
          $pb.ClientContext? ctx, UpdateMailSettingsRequest request) =>
      _client.invoke<UpdateMailSettingsResponse>(ctx, 'MailService',
          'UpdateMailSettings', request, UpdateMailSettingsResponse());

  /// SendTestMail sends a short test e-mail with the saved settings.
  $async.Future<SendTestMailResponse> sendTestMail(
          $pb.ClientContext? ctx, SendTestMailRequest request) =>
      _client.invoke<SendTestMailResponse>(
          ctx, 'MailService', 'SendTestMail', request, SendTestMailResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
