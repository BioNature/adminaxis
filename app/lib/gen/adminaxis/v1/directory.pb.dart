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
    ActiveDirectory? activeDirectory,
  }) {
    final result = DirectorySettings._();
    if (mode != null) result.mode = mode;
    if (configureTime != null) result.configureTime = configureTime;
    if (availableRoles != null) result.availableRoles.addAll(availableRoles);
    if (activeDirectory != null) result.activeDirectory = activeDirectory;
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
    ..aOM<ActiveDirectory>(4, _omitFieldNames ? '' : 'activeDirectory',
        subBuilder: ActiveDirectory.$_createMessage)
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

  /// Mode 2: the connection, without the password.
  @$pb.TagNumber(4)
  ActiveDirectory get activeDirectory => $_getN(3);
  @$pb.TagNumber(4)
  set activeDirectory(ActiveDirectory value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasActiveDirectory() => $_has(3);
  @$pb.TagNumber(4)
  void clearActiveDirectory() => $_clearField(4);
  @$pb.TagNumber(4)
  ActiveDirectory ensureActiveDirectory() => $_ensure(3);
}

class GetDirectorySettingsRequest extends $pb.GeneratedMessage {
  factory GetDirectorySettingsRequest({
    $core.bool? checkConnection,
  }) {
    final result = GetDirectorySettingsRequest._();
    if (checkConnection != null) result.checkConnection = checkConnection;
    return result;
  }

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
    ..aOB(1, _omitFieldNames ? '' : 'checkConnection')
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

  /// Also test the connection to an external directory (slower).
  @$pb.TagNumber(1)
  $core.bool get checkConnection => $_getBF(0);
  @$pb.TagNumber(1)
  set checkConnection($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCheckConnection() => $_has(0);
  @$pb.TagNumber(1)
  void clearCheckConnection() => $_clearField(1);
}

class GetDirectorySettingsResponse extends $pb.GeneratedMessage {
  factory GetDirectorySettingsResponse({
    DirectorySettings? settings,
    DirectoryCheck? check_2,
  }) {
    final result = GetDirectorySettingsResponse._();
    if (settings != null) result.settings = settings;
    if (check_2 != null) result.check_2 = check_2;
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
    ..aOM<DirectoryCheck>(2, _omitFieldNames ? '' : 'check',
        subBuilder: DirectoryCheck.$_createMessage)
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

  /// Set when check_connection was requested and the directory is external.
  @$pb.TagNumber(2)
  DirectoryCheck get check_2 => $_getN(1);
  @$pb.TagNumber(2)
  set check_2(DirectoryCheck value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasCheck_2() => $_has(1);
  @$pb.TagNumber(2)
  void clearCheck_2() => $_clearField(2);
  @$pb.TagNumber(2)
  DirectoryCheck ensureCheck_2() => $_ensure(1);
}

/// DirectoryCheck is the result of testing an external directory.
class DirectoryCheck extends $pb.GeneratedMessage {
  factory DirectoryCheck({
    $core.String? error,
    $core.int? userCount,
    $core.Iterable<$core.String>? roleGroups,
    $core.bool? writable,
    $0.Timestamp? lastContactTime,
  }) {
    final result = DirectoryCheck._();
    if (error != null) result.error = error;
    if (userCount != null) result.userCount = userCount;
    if (roleGroups != null) result.roleGroups.addAll(roleGroups);
    if (writable != null) result.writable = writable;
    if (lastContactTime != null) result.lastContactTime = lastContactTime;
    return result;
  }

  DirectoryCheck._();

  factory DirectoryCheck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectoryCheck()..mergeFromBuffer(data, registry);
  factory DirectoryCheck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectoryCheck()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirectoryCheck',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DirectoryCheck.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'error')
    ..aI(2, _omitFieldNames ? '' : 'userCount')
    ..pPS(3, _omitFieldNames ? '' : 'roleGroups')
    ..aOB(4, _omitFieldNames ? '' : 'writable')
    ..aOM<$0.Timestamp>(5, _omitFieldNames ? '' : 'lastContactTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectoryCheck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectoryCheck copyWith(void Function(DirectoryCheck) updates) =>
      super.copyWith((message) => updates(message as DirectoryCheck))
          as DirectoryCheck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DirectoryCheck() / DirectoryCheck.new instead')
  static DirectoryCheck create() => DirectoryCheck._();
  static $pb.GeneratedMessage $_createMessage() => DirectoryCheck._();
  @$core.override
  DirectoryCheck createEmptyInstance() => DirectoryCheck._();
  @$core.pragma('dart2js:noInline')
  static DirectoryCheck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DirectoryCheck>(
          DirectoryCheck.$_createMessage);
  static DirectoryCheck? _defaultInstance;

  /// Empty when everything works; otherwise what is wrong.
  @$pb.TagNumber(1)
  $core.String get error => $_getSZ(0);
  @$pb.TagNumber(1)
  set error($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasError() => $_has(0);
  @$pb.TagNumber(1)
  void clearError() => $_clearField(1);

  /// Accounts in the start branch.
  @$pb.TagNumber(2)
  $core.int get userCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set userCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserCount() => $_clearField(2);

  /// Groups with the "AA" prefix in the start branch.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get roleGroups => $_getList(2);

  /// The service account may create accounts in the start branch (Active
  /// Directory: delegated with scripts/ad-delegation.ps1). False means
  /// AdminAxis only reads the directory.
  @$pb.TagNumber(4)
  $core.bool get writable => $_getBF(3);
  @$pb.TagNumber(4)
  set writable($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasWritable() => $_has(3);
  @$pb.TagNumber(4)
  void clearWritable() => $_clearField(4);

  /// Last time AdminAxis reached the directory with the saved settings (the
  /// service account logged in), since the Control Plane started. Unset when
  /// that has not happened yet. AdminAxis reads the directory live (group
  /// membership is reused for up to a minute), so there is no separate sync.
  @$pb.TagNumber(5)
  $0.Timestamp get lastContactTime => $_getN(4);
  @$pb.TagNumber(5)
  set lastContactTime($0.Timestamp value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasLastContactTime() => $_has(4);
  @$pb.TagNumber(5)
  void clearLastContactTime() => $_clearField(5);
  @$pb.TagNumber(5)
  $0.Timestamp ensureLastContactTime() => $_ensure(4);
}

enum ConfigureDirectoryRequest_Source { internal, activeDirectory, notSet }

class ConfigureDirectoryRequest extends $pb.GeneratedMessage {
  factory ConfigureDirectoryRequest({
    InternalDirectory? internal,
    ActiveDirectory? activeDirectory,
    $core.bool? validateOnly,
  }) {
    final result = ConfigureDirectoryRequest._();
    if (internal != null) result.internal = internal;
    if (activeDirectory != null) result.activeDirectory = activeDirectory;
    if (validateOnly != null) result.validateOnly = validateOnly;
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
    2: ConfigureDirectoryRequest_Source.activeDirectory,
    0: ConfigureDirectoryRequest_Source.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigureDirectoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfigureDirectoryRequest.$_createMessage)
    ..oo(0, [1, 2])
    ..aOM<InternalDirectory>(1, _omitFieldNames ? '' : 'internal',
        subBuilder: InternalDirectory.$_createMessage)
    ..aOM<ActiveDirectory>(2, _omitFieldNames ? '' : 'activeDirectory',
        subBuilder: ActiveDirectory.$_createMessage)
    ..aOB(3, _omitFieldNames ? '' : 'validateOnly')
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
  @$pb.TagNumber(2)
  ConfigureDirectoryRequest_Source whichSource() =>
      _ConfigureDirectoryRequest_SourceByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearSource() => $_clearField($_whichOneof(0));

  /// Mode 1.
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

  /// Mode 2. External OpenLDAP follows later.
  @$pb.TagNumber(2)
  ActiveDirectory get activeDirectory => $_getN(1);
  @$pb.TagNumber(2)
  set activeDirectory(ActiveDirectory value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasActiveDirectory() => $_has(1);
  @$pb.TagNumber(2)
  void clearActiveDirectory() => $_clearField(2);
  @$pb.TagNumber(2)
  ActiveDirectory ensureActiveDirectory() => $_ensure(1);

  /// Only test the settings (an external directory: connect, log in as the
  /// service account, read the start branch) and answer what was found;
  /// nothing is saved. Lets a person check before the mode, which is chosen
  /// once, is set.
  @$pb.TagNumber(3)
  $core.bool get validateOnly => $_getBF(2);
  @$pb.TagNumber(3)
  set validateOnly($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasValidateOnly() => $_has(2);
  @$pb.TagNumber(3)
  void clearValidateOnly() => $_clearField(3);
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

/// ActiveDirectory is the connection to Active Directory (mode 2): LDAPS
/// only, read-only, with a dedicated service account. Login is the bare
/// sAMAccountName; roles are groups named like the role in the start branch
/// (nested membership counts).
class ActiveDirectory extends $pb.GeneratedMessage {
  factory ActiveDirectory({
    $core.String? address,
    $core.String? serverName,
    $core.String? baseDn,
    $core.String? bindUser,
    $core.String? bindPassword,
    $core.String? caCertPem,
  }) {
    final result = ActiveDirectory._();
    if (address != null) result.address = address;
    if (serverName != null) result.serverName = serverName;
    if (baseDn != null) result.baseDn = baseDn;
    if (bindUser != null) result.bindUser = bindUser;
    if (bindPassword != null) result.bindPassword = bindPassword;
    if (caCertPem != null) result.caCertPem = caCertPem;
    return result;
  }

  ActiveDirectory._();

  factory ActiveDirectory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActiveDirectory()..mergeFromBuffer(data, registry);
  factory ActiveDirectory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActiveDirectory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActiveDirectory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ActiveDirectory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'address')
    ..aOS(2, _omitFieldNames ? '' : 'serverName')
    ..aOS(3, _omitFieldNames ? '' : 'baseDn')
    ..aOS(4, _omitFieldNames ? '' : 'bindUser')
    ..aOS(5, _omitFieldNames ? '' : 'bindPassword')
    ..aOS(6, _omitFieldNames ? '' : 'caCertPem')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActiveDirectory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActiveDirectory copyWith(void Function(ActiveDirectory) updates) =>
      super.copyWith((message) => updates(message as ActiveDirectory))
          as ActiveDirectory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActiveDirectory() / ActiveDirectory.new instead')
  static ActiveDirectory create() => ActiveDirectory._();
  static $pb.GeneratedMessage $_createMessage() => ActiveDirectory._();
  @$core.override
  ActiveDirectory createEmptyInstance() => ActiveDirectory._();
  @$core.pragma('dart2js:noInline')
  static ActiveDirectory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActiveDirectory>(
          ActiveDirectory.$_createMessage);
  static ActiveDirectory? _defaultInstance;

  /// Domain controller: host or host:port (default port 636), e.g. an IP
  /// address.
  @$pb.TagNumber(1)
  $core.String get address => $_getSZ(0);
  @$pb.TagNumber(1)
  set address($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearAddress() => $_clearField(1);

  /// Name in the controller's certificate, e.g. "DC01.firma.lan". Empty: the
  /// host part of address.
  @$pb.TagNumber(2)
  $core.String get serverName => $_getSZ(1);
  @$pb.TagNumber(2)
  set serverName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServerName() => $_has(1);
  @$pb.TagNumber(2)
  void clearServerName() => $_clearField(2);

  /// Start branch: only accounts and groups in it and below are visible,
  /// e.g. "OU=Biuro,OU=Firma,DC=firma,DC=lan".
  @$pb.TagNumber(3)
  $core.String get baseDn => $_getSZ(2);
  @$pb.TagNumber(3)
  set baseDn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBaseDn() => $_has(2);
  @$pb.TagNumber(3)
  void clearBaseDn() => $_clearField(3);

  /// Service account, e.g. "svc-adminaxis@firma.lan" (or its DN). A normal
  /// domain user is enough.
  @$pb.TagNumber(4)
  $core.String get bindUser => $_getSZ(3);
  @$pb.TagNumber(4)
  set bindUser($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBindUser() => $_has(3);
  @$pb.TagNumber(4)
  void clearBindUser() => $_clearField(4);

  /// Input only: never returned. When changing settings, empty keeps the
  /// saved password.
  @$pb.TagNumber(5)
  $core.String get bindPassword => $_getSZ(4);
  @$pb.TagNumber(5)
  set bindPassword($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBindPassword() => $_has(4);
  @$pb.TagNumber(5)
  void clearBindPassword() => $_clearField(5);

  /// PEM certificate(s) of the CA that issued the controller's certificate,
  /// trusted for this connection in addition to the system's CAs. When
  /// changing settings, empty keeps the saved one.
  @$pb.TagNumber(6)
  $core.String get caCertPem => $_getSZ(5);
  @$pb.TagNumber(6)
  set caCertPem($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCaCertPem() => $_has(5);
  @$pb.TagNumber(6)
  void clearCaCertPem() => $_clearField(6);
}

class ConfigureDirectoryResponse extends $pb.GeneratedMessage {
  factory ConfigureDirectoryResponse({
    DirectorySettings? settings,
    DirectoryCheck? check_2,
  }) {
    final result = ConfigureDirectoryResponse._();
    if (settings != null) result.settings = settings;
    if (check_2 != null) result.check_2 = check_2;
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
    ..aOM<DirectoryCheck>(2, _omitFieldNames ? '' : 'check',
        subBuilder: DirectoryCheck.$_createMessage)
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

  /// What the test of an external directory found.
  @$pb.TagNumber(2)
  DirectoryCheck get check_2 => $_getN(1);
  @$pb.TagNumber(2)
  set check_2(DirectoryCheck value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasCheck_2() => $_has(1);
  @$pb.TagNumber(2)
  void clearCheck_2() => $_clearField(2);
  @$pb.TagNumber(2)
  DirectoryCheck ensureCheck_2() => $_ensure(1);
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

  /// ConfigureDirectory chooses the user directory (SuperAdmin only). An
  /// external directory is tested before anything is saved. The mode is
  /// chosen once; afterwards only an external directory's settings can be
  /// changed (e.g. a new service account password). Leaving mode 1 is a
  /// separate migration.
  $async.Future<ConfigureDirectoryResponse> configureDirectory(
          $pb.ClientContext? ctx, ConfigureDirectoryRequest request) =>
      _client.invoke<ConfigureDirectoryResponse>(ctx, 'DirectoryService',
          'ConfigureDirectory', request, ConfigureDirectoryResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
