// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/directory.proto.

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

import 'directory.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'directory.pbenum.dart';

class DirectorySettings extends $pb.GeneratedMessage {
  factory DirectorySettings({
    DirectoryMode? mode,
    $0.Timestamp? configureTime,
    $core.Iterable<$core.String>? availableRoles,
  }) {
    final result = DirectorySettings._();
    if (mode != null) result.mode = mode;
    if (configureTime != null) result.configureTime = configureTime;
    if (availableRoles != null) result.availableRoles.addAll(availableRoles);
    return result;
  }

  DirectorySettings._();

  factory DirectorySettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectorySettings()..mergeFromBuffer(data, registry);
  factory DirectorySettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectorySettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirectorySettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DirectorySettings.$_createMessage)
    ..aE<DirectoryMode>(1, _omitFieldNames ? '' : 'mode',
        enumValues: DirectoryMode.values)
    ..aOM<$0.Timestamp>(2, _omitFieldNames ? '' : 'configureTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..pPS(3, _omitFieldNames ? '' : 'availableRoles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectorySettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectorySettings copyWith(void Function(DirectorySettings) updates) =>
      super.copyWith((message) => updates(message as DirectorySettings))
          as DirectorySettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DirectorySettings() / DirectorySettings.new instead')
  static DirectorySettings create() => DirectorySettings._();
  static $pb.GeneratedMessage $_createMessage() => DirectorySettings._();
  @$core.override
  DirectorySettings createEmptyInstance() => DirectorySettings._();
  @$core.pragma('dart2js:noInline')
  static DirectorySettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DirectorySettings>(
          DirectorySettings.$_createMessage);
  static DirectorySettings? _defaultInstance;

  @$pb.TagNumber(1)
  DirectoryMode get mode => $_getN(0);
  @$pb.TagNumber(1)
  set mode(DirectoryMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);

  /// When the mode was chosen; empty while not configured.
  @$pb.TagNumber(2)
  $0.Timestamp get configureTime => $_getN(1);
  @$pb.TagNumber(2)
  set configureTime($0.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasConfigureTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearConfigureTime() => $_clearField(2);
  @$pb.TagNumber(2)
  $0.Timestamp ensureConfigureTime() => $_ensure(1);

  /// Names of the roles defined in AdminAxis that can be granted, e.g.
  /// "AAAdmin" (see RoleService). Each is a directory group with the same
  /// name.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get availableRoles => $_getList(2);
}

class GetDirectorySettingsRequest extends $pb.GeneratedMessage {
  factory GetDirectorySettingsRequest() => GetDirectorySettingsRequest._();

  GetDirectorySettingsRequest._();

  factory GetDirectorySettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDirectorySettingsRequest()..mergeFromBuffer(data, registry);
  factory GetDirectorySettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDirectorySettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDirectorySettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetDirectorySettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDirectorySettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDirectorySettingsRequest copyWith(
          void Function(GetDirectorySettingsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetDirectorySettingsRequest))
          as GetDirectorySettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDirectorySettingsRequest() / GetDirectorySettingsRequest.new instead')
  static GetDirectorySettingsRequest create() =>
      GetDirectorySettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDirectorySettingsRequest._();
  @$core.override
  GetDirectorySettingsRequest createEmptyInstance() =>
      GetDirectorySettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDirectorySettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDirectorySettingsRequest>(
          GetDirectorySettingsRequest.$_createMessage);
  static GetDirectorySettingsRequest? _defaultInstance;
}

class GetDirectorySettingsResponse extends $pb.GeneratedMessage {
  factory GetDirectorySettingsResponse({
    DirectorySettings? settings,
  }) {
    final result = GetDirectorySettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  GetDirectorySettingsResponse._();

  factory GetDirectorySettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDirectorySettingsResponse()..mergeFromBuffer(data, registry);
  factory GetDirectorySettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDirectorySettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDirectorySettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetDirectorySettingsResponse.$_createMessage)
    ..aOM<DirectorySettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: DirectorySettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDirectorySettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDirectorySettingsResponse copyWith(
          void Function(GetDirectorySettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetDirectorySettingsResponse))
          as GetDirectorySettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDirectorySettingsResponse() / GetDirectorySettingsResponse.new instead')
  static GetDirectorySettingsResponse create() =>
      GetDirectorySettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDirectorySettingsResponse._();
  @$core.override
  GetDirectorySettingsResponse createEmptyInstance() =>
      GetDirectorySettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDirectorySettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDirectorySettingsResponse>(
          GetDirectorySettingsResponse.$_createMessage);
  static GetDirectorySettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  DirectorySettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(DirectorySettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  DirectorySettings ensureSettings() => $_ensure(0);
}

enum ConfigureDirectoryRequest_Source { internal, notSet }

class ConfigureDirectoryRequest extends $pb.GeneratedMessage {
  factory ConfigureDirectoryRequest({
    InternalDirectory? internal,
  }) {
    final result = ConfigureDirectoryRequest._();
    if (internal != null) result.internal = internal;
    return result;
  }

  ConfigureDirectoryRequest._();

  factory ConfigureDirectoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigureDirectoryRequest()..mergeFromBuffer(data, registry);
  factory ConfigureDirectoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigureDirectoryRequest()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ConfigureDirectoryRequest_Source>
      _ConfigureDirectoryRequest_SourceByTag = {
    1: ConfigureDirectoryRequest_Source.internal,
    0: ConfigureDirectoryRequest_Source.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigureDirectoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfigureDirectoryRequest.$_createMessage)
    ..oo(0, [1])
    ..aOM<InternalDirectory>(1, _omitFieldNames ? '' : 'internal',
        subBuilder: InternalDirectory.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigureDirectoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigureDirectoryRequest copyWith(
          void Function(ConfigureDirectoryRequest) updates) =>
      super.copyWith((message) => updates(message as ConfigureDirectoryRequest))
          as ConfigureDirectoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfigureDirectoryRequest() / ConfigureDirectoryRequest.new instead')
  static ConfigureDirectoryRequest create() => ConfigureDirectoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfigureDirectoryRequest._();
  @$core.override
  ConfigureDirectoryRequest createEmptyInstance() =>
      ConfigureDirectoryRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfigureDirectoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfigureDirectoryRequest>(
          ConfigureDirectoryRequest.$_createMessage);
  static ConfigureDirectoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  ConfigureDirectoryRequest_Source whichSource() =>
      _ConfigureDirectoryRequest_SourceByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  void clearSource() => $_clearField($_whichOneof(0));

  /// Mode 1. Active Directory and external OpenLDAP follow later.
  @$pb.TagNumber(1)
  InternalDirectory get internal => $_getN(0);
  @$pb.TagNumber(1)
  set internal(InternalDirectory value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasInternal() => $_has(0);
  @$pb.TagNumber(1)
  void clearInternal() => $_clearField(1);
  @$pb.TagNumber(1)
  InternalDirectory ensureInternal() => $_ensure(0);
}

/// InternalDirectory has no settings: the internal OpenLDAP is created by the
/// installer.
class InternalDirectory extends $pb.GeneratedMessage {
  factory InternalDirectory() => InternalDirectory._();

  InternalDirectory._();

  factory InternalDirectory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InternalDirectory()..mergeFromBuffer(data, registry);
  factory InternalDirectory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InternalDirectory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InternalDirectory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: InternalDirectory.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InternalDirectory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InternalDirectory copyWith(void Function(InternalDirectory) updates) =>
      super.copyWith((message) => updates(message as InternalDirectory))
          as InternalDirectory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use InternalDirectory() / InternalDirectory.new instead')
  static InternalDirectory create() => InternalDirectory._();
  static $pb.GeneratedMessage $_createMessage() => InternalDirectory._();
  @$core.override
  InternalDirectory createEmptyInstance() => InternalDirectory._();
  @$core.pragma('dart2js:noInline')
  static InternalDirectory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<InternalDirectory>(
          InternalDirectory.$_createMessage);
  static InternalDirectory? _defaultInstance;
}

class ConfigureDirectoryResponse extends $pb.GeneratedMessage {
  factory ConfigureDirectoryResponse({
    DirectorySettings? settings,
  }) {
    final result = ConfigureDirectoryResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  ConfigureDirectoryResponse._();

  factory ConfigureDirectoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigureDirectoryResponse()..mergeFromBuffer(data, registry);
  factory ConfigureDirectoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigureDirectoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigureDirectoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfigureDirectoryResponse.$_createMessage)
    ..aOM<DirectorySettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: DirectorySettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigureDirectoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigureDirectoryResponse copyWith(
          void Function(ConfigureDirectoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfigureDirectoryResponse))
          as ConfigureDirectoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfigureDirectoryResponse() / ConfigureDirectoryResponse.new instead')
  static ConfigureDirectoryResponse create() => ConfigureDirectoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfigureDirectoryResponse._();
  @$core.override
  ConfigureDirectoryResponse createEmptyInstance() =>
      ConfigureDirectoryResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfigureDirectoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfigureDirectoryResponse>(
          ConfigureDirectoryResponse.$_createMessage);
  static ConfigureDirectoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  DirectorySettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(DirectorySettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  DirectorySettings ensureSettings() => $_ensure(0);
}

/// DirectoryService configures where AdminAxis users come from. Choosing the
/// user directory is the first configuration step: until then only account 0
/// can log in and every other service answers FAILED_PRECONDITION.
class DirectoryServiceApi {
  final $pb.RpcClient _client;

  DirectoryServiceApi(this._client);

  /// GetDirectorySettings returns the configured user directory.
  $async.Future<GetDirectorySettingsResponse> getDirectorySettings(
          $pb.ClientContext? ctx, GetDirectorySettingsRequest request) =>
      _client.invoke<GetDirectorySettingsResponse>(ctx, 'DirectoryService',
          'GetDirectorySettings', request, GetDirectorySettingsResponse());

  /// ConfigureDirectory chooses the user directory (SuperAdmin only). It can
  /// be called once; changing the mode later is a separate migration.
  $async.Future<ConfigureDirectoryResponse> configureDirectory(
          $pb.ClientContext? ctx, ConfigureDirectoryRequest request) =>
      _client.invoke<ConfigureDirectoryResponse>(ctx, 'DirectoryService',
          'ConfigureDirectory', request, ConfigureDirectoryResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
