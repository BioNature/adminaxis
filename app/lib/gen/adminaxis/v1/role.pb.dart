// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/role.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart'
    as $1;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

import 'role.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'role.pbenum.dart';

/// Module is a part of AdminAxis that permissions are granted for.
class Module extends $pb.GeneratedMessage {
  factory Module({
    $core.String? id,
    $core.String? displayName,
    $core.Iterable<Permission>? permissions,
  }) {
    final result = Module._();
    if (id != null) result.id = id;
    if (displayName != null) result.displayName = displayName;
    if (permissions != null) result.permissions.addAll(permissions);
    return result;
  }

  Module._();

  factory Module.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Module()..mergeFromBuffer(data, registry);
  factory Module.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Module()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Module',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: Module.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..pPM<Permission>(3, _omitFieldNames ? '' : 'permissions',
        subBuilder: Permission.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Module clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Module copyWith(void Function(Module) updates) =>
      super.copyWith((message) => updates(message as Module)) as Module;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Module() / Module.new instead')
  static Module create() => Module._();
  static $pb.GeneratedMessage $_createMessage() => Module._();
  @$core.override
  Module createEmptyInstance() => Module._();
  @$core.pragma('dart2js:noInline')
  static Module getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Module>(Module.$_createMessage);
  static Module? _defaultInstance;

  /// Stable identifier, e.g. "users".
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Human-readable name, e.g. "Użytkownicy".
  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Permission> get permissions => $_getList(2);
}

/// Permission is one operation of a module.
class Permission extends $pb.GeneratedMessage {
  factory Permission({
    $core.String? id,
    $core.String? displayName,
  }) {
    final result = Permission._();
    if (id != null) result.id = id;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  Permission._();

  factory Permission.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Permission()..mergeFromBuffer(data, registry);
  factory Permission.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Permission()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Permission',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: Permission.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Permission clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Permission copyWith(void Function(Permission) updates) =>
      super.copyWith((message) => updates(message as Permission)) as Permission;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Permission() / Permission.new instead')
  static Permission create() => Permission._();
  static $pb.GeneratedMessage $_createMessage() => Permission._();
  @$core.override
  Permission createEmptyInstance() => Permission._();
  @$core.pragma('dart2js:noInline')
  static Permission getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Permission>(Permission.$_createMessage);
  static Permission? _defaultInstance;

  /// Stable identifier, e.g. "users.create".
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Human-readable name, e.g. "Zakładanie kont".
  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);
}

class Role extends $pb.GeneratedMessage {
  factory Role({
    $core.String? name,
    $core.String? description,
    $core.Iterable<$core.String>? permissions,
    $core.bool? allPermissions,
    $core.bool? builtin,
    $core.int? memberCount,
    $0.Timestamp? createTime,
    $0.Timestamp? updateTime,
    RoleGroupState? groupState,
  }) {
    final result = Role._();
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (permissions != null) result.permissions.addAll(permissions);
    if (allPermissions != null) result.allPermissions = allPermissions;
    if (builtin != null) result.builtin = builtin;
    if (memberCount != null) result.memberCount = memberCount;
    if (createTime != null) result.createTime = createTime;
    if (updateTime != null) result.updateTime = updateTime;
    if (groupState != null) result.groupState = groupState;
    return result;
  }

  Role._();

  factory Role.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Role()..mergeFromBuffer(data, registry);
  factory Role.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Role()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Role',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: Role.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..pPS(3, _omitFieldNames ? '' : 'permissions')
    ..aOB(4, _omitFieldNames ? '' : 'allPermissions')
    ..aOB(5, _omitFieldNames ? '' : 'builtin')
    ..aI(6, _omitFieldNames ? '' : 'memberCount')
    ..aOM<$0.Timestamp>(7, _omitFieldNames ? '' : 'createTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(8, _omitFieldNames ? '' : 'updateTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aE<RoleGroupState>(9, _omitFieldNames ? '' : 'groupState',
        enumValues: RoleGroupState.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Role clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Role copyWith(void Function(Role) updates) =>
      super.copyWith((message) => updates(message as Role)) as Role;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Role() / Role.new instead')
  static Role create() => Role._();
  static $pb.GeneratedMessage $_createMessage() => Role._();
  @$core.override
  Role createEmptyInstance() => Role._();
  @$core.pragma('dart2js:noInline')
  static Role getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Role>(Role.$_createMessage);
  static Role? _defaultInstance;

  /// "AA" followed by 1–30 letters or digits, e.g. "AARegistrar". Unique
  /// regardless of letter case. "SuperAdmin" for account 0.
  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);

  /// Permission identifiers. Empty when all_permissions is set.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get permissions => $_getList(2);

  /// Every permission, including those of modules installed later. Only the
  /// built-in roles have it.
  @$pb.TagNumber(4)
  $core.bool get allPermissions => $_getBF(3);
  @$pb.TagNumber(4)
  set allPermissions($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAllPermissions() => $_has(3);
  @$pb.TagNumber(4)
  void clearAllPermissions() => $_clearField(4);

  /// SuperAdmin and AAAdmin: cannot be deleted or renamed.
  @$pb.TagNumber(5)
  $core.bool get builtin => $_getBF(4);
  @$pb.TagNumber(5)
  set builtin($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBuiltin() => $_has(4);
  @$pb.TagNumber(5)
  void clearBuiltin() => $_clearField(5);

  /// Output only. People who have the role.
  @$pb.TagNumber(6)
  $core.int get memberCount => $_getIZ(5);
  @$pb.TagNumber(6)
  set memberCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMemberCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearMemberCount() => $_clearField(6);

  /// Output only.
  @$pb.TagNumber(7)
  $0.Timestamp get createTime => $_getN(6);
  @$pb.TagNumber(7)
  set createTime($0.Timestamp value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasCreateTime() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreateTime() => $_clearField(7);
  @$pb.TagNumber(7)
  $0.Timestamp ensureCreateTime() => $_ensure(6);

  /// Output only.
  @$pb.TagNumber(8)
  $0.Timestamp get updateTime => $_getN(7);
  @$pb.TagNumber(8)
  set updateTime($0.Timestamp value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasUpdateTime() => $_has(7);
  @$pb.TagNumber(8)
  void clearUpdateTime() => $_clearField(8);
  @$pb.TagNumber(8)
  $0.Timestamp ensureUpdateTime() => $_ensure(7);

  /// Output only. Whether the directory has a group with the role's name.
  @$pb.TagNumber(9)
  RoleGroupState get groupState => $_getN(8);
  @$pb.TagNumber(9)
  set groupState(RoleGroupState value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasGroupState() => $_has(8);
  @$pb.TagNumber(9)
  void clearGroupState() => $_clearField(9);
}

class ListPermissionsRequest extends $pb.GeneratedMessage {
  factory ListPermissionsRequest() => ListPermissionsRequest._();

  ListPermissionsRequest._();

  factory ListPermissionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPermissionsRequest()..mergeFromBuffer(data, registry);
  factory ListPermissionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPermissionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPermissionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListPermissionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPermissionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPermissionsRequest copyWith(
          void Function(ListPermissionsRequest) updates) =>
      super.copyWith((message) => updates(message as ListPermissionsRequest))
          as ListPermissionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListPermissionsRequest() / ListPermissionsRequest.new instead')
  static ListPermissionsRequest create() => ListPermissionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListPermissionsRequest._();
  @$core.override
  ListPermissionsRequest createEmptyInstance() => ListPermissionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListPermissionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPermissionsRequest>(
          ListPermissionsRequest.$_createMessage);
  static ListPermissionsRequest? _defaultInstance;
}

class ListPermissionsResponse extends $pb.GeneratedMessage {
  factory ListPermissionsResponse({
    $core.Iterable<Module>? modules,
  }) {
    final result = ListPermissionsResponse._();
    if (modules != null) result.modules.addAll(modules);
    return result;
  }

  ListPermissionsResponse._();

  factory ListPermissionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPermissionsResponse()..mergeFromBuffer(data, registry);
  factory ListPermissionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPermissionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPermissionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListPermissionsResponse.$_createMessage)
    ..pPM<Module>(1, _omitFieldNames ? '' : 'modules',
        subBuilder: Module.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPermissionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPermissionsResponse copyWith(
          void Function(ListPermissionsResponse) updates) =>
      super.copyWith((message) => updates(message as ListPermissionsResponse))
          as ListPermissionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListPermissionsResponse() / ListPermissionsResponse.new instead')
  static ListPermissionsResponse create() => ListPermissionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListPermissionsResponse._();
  @$core.override
  ListPermissionsResponse createEmptyInstance() => ListPermissionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListPermissionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPermissionsResponse>(
          ListPermissionsResponse.$_createMessage);
  static ListPermissionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Module> get modules => $_getList(0);
}

class ListRolesRequest extends $pb.GeneratedMessage {
  factory ListRolesRequest() => ListRolesRequest._();

  ListRolesRequest._();

  factory ListRolesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRolesRequest()..mergeFromBuffer(data, registry);
  factory ListRolesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRolesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRolesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListRolesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRolesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRolesRequest copyWith(void Function(ListRolesRequest) updates) =>
      super.copyWith((message) => updates(message as ListRolesRequest))
          as ListRolesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListRolesRequest() / ListRolesRequest.new instead')
  static ListRolesRequest create() => ListRolesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListRolesRequest._();
  @$core.override
  ListRolesRequest createEmptyInstance() => ListRolesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListRolesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListRolesRequest>(
          ListRolesRequest.$_createMessage);
  static ListRolesRequest? _defaultInstance;
}

class ListRolesResponse extends $pb.GeneratedMessage {
  factory ListRolesResponse({
    $core.Iterable<Role>? roles,
    $core.bool? directoryUnavailable,
  }) {
    final result = ListRolesResponse._();
    if (roles != null) result.roles.addAll(roles);
    if (directoryUnavailable != null)
      result.directoryUnavailable = directoryUnavailable;
    return result;
  }

  ListRolesResponse._();

  factory ListRolesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRolesResponse()..mergeFromBuffer(data, registry);
  factory ListRolesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRolesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRolesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListRolesResponse.$_createMessage)
    ..pPM<Role>(1, _omitFieldNames ? '' : 'roles',
        subBuilder: Role.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'directoryUnavailable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRolesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRolesResponse copyWith(void Function(ListRolesResponse) updates) =>
      super.copyWith((message) => updates(message as ListRolesResponse))
          as ListRolesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListRolesResponse() / ListRolesResponse.new instead')
  static ListRolesResponse create() => ListRolesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListRolesResponse._();
  @$core.override
  ListRolesResponse createEmptyInstance() => ListRolesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListRolesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListRolesResponse>(
          ListRolesResponse.$_createMessage);
  static ListRolesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Role> get roles => $_getList(0);

  /// The user directory did not answer: member counts are 0 and group
  /// states unknown; the definitions are complete.
  @$pb.TagNumber(2)
  $core.bool get directoryUnavailable => $_getBF(1);
  @$pb.TagNumber(2)
  set directoryUnavailable($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDirectoryUnavailable() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirectoryUnavailable() => $_clearField(2);
}

class GetRoleRequest extends $pb.GeneratedMessage {
  factory GetRoleRequest({
    $core.String? name,
  }) {
    final result = GetRoleRequest._();
    if (name != null) result.name = name;
    return result;
  }

  GetRoleRequest._();

  factory GetRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoleRequest()..mergeFromBuffer(data, registry);
  factory GetRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRoleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoleRequest copyWith(void Function(GetRoleRequest) updates) =>
      super.copyWith((message) => updates(message as GetRoleRequest))
          as GetRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRoleRequest() / GetRoleRequest.new instead')
  static GetRoleRequest create() => GetRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetRoleRequest._();
  @$core.override
  GetRoleRequest createEmptyInstance() => GetRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static GetRoleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRoleRequest>(
          GetRoleRequest.$_createMessage);
  static GetRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class GetRoleResponse extends $pb.GeneratedMessage {
  factory GetRoleResponse({
    Role? role,
    $core.bool? directoryUnavailable,
  }) {
    final result = GetRoleResponse._();
    if (role != null) result.role = role;
    if (directoryUnavailable != null)
      result.directoryUnavailable = directoryUnavailable;
    return result;
  }

  GetRoleResponse._();

  factory GetRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoleResponse()..mergeFromBuffer(data, registry);
  factory GetRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRoleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetRoleResponse.$_createMessage)
    ..aOM<Role>(1, _omitFieldNames ? '' : 'role',
        subBuilder: Role.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'directoryUnavailable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRoleResponse copyWith(void Function(GetRoleResponse) updates) =>
      super.copyWith((message) => updates(message as GetRoleResponse))
          as GetRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetRoleResponse() / GetRoleResponse.new instead')
  static GetRoleResponse create() => GetRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetRoleResponse._();
  @$core.override
  GetRoleResponse createEmptyInstance() => GetRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static GetRoleResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetRoleResponse>(
          GetRoleResponse.$_createMessage);
  static GetRoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Role get role => $_getN(0);
  @$pb.TagNumber(1)
  set role(Role value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRole() => $_has(0);
  @$pb.TagNumber(1)
  void clearRole() => $_clearField(1);
  @$pb.TagNumber(1)
  Role ensureRole() => $_ensure(0);

  /// As in ListRolesResponse.
  @$pb.TagNumber(2)
  $core.bool get directoryUnavailable => $_getBF(1);
  @$pb.TagNumber(2)
  set directoryUnavailable($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDirectoryUnavailable() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirectoryUnavailable() => $_clearField(2);
}

class CreateRoleRequest extends $pb.GeneratedMessage {
  factory CreateRoleRequest({
    Role? role,
  }) {
    final result = CreateRoleRequest._();
    if (role != null) result.role = role;
    return result;
  }

  CreateRoleRequest._();

  factory CreateRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoleRequest()..mergeFromBuffer(data, registry);
  factory CreateRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateRoleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateRoleRequest.$_createMessage)
    ..aOM<Role>(1, _omitFieldNames ? '' : 'role',
        subBuilder: Role.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoleRequest copyWith(void Function(CreateRoleRequest) updates) =>
      super.copyWith((message) => updates(message as CreateRoleRequest))
          as CreateRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateRoleRequest() / CreateRoleRequest.new instead')
  static CreateRoleRequest create() => CreateRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateRoleRequest._();
  @$core.override
  CreateRoleRequest createEmptyInstance() => CreateRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateRoleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateRoleRequest>(
          CreateRoleRequest.$_createMessage);
  static CreateRoleRequest? _defaultInstance;

  /// name, description and permissions are used; all_permissions must be
  /// false.
  @$pb.TagNumber(1)
  Role get role => $_getN(0);
  @$pb.TagNumber(1)
  set role(Role value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRole() => $_has(0);
  @$pb.TagNumber(1)
  void clearRole() => $_clearField(1);
  @$pb.TagNumber(1)
  Role ensureRole() => $_ensure(0);
}

class CreateRoleResponse extends $pb.GeneratedMessage {
  factory CreateRoleResponse({
    Role? role,
  }) {
    final result = CreateRoleResponse._();
    if (role != null) result.role = role;
    return result;
  }

  CreateRoleResponse._();

  factory CreateRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoleResponse()..mergeFromBuffer(data, registry);
  factory CreateRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateRoleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateRoleResponse.$_createMessage)
    ..aOM<Role>(1, _omitFieldNames ? '' : 'role',
        subBuilder: Role.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoleResponse copyWith(void Function(CreateRoleResponse) updates) =>
      super.copyWith((message) => updates(message as CreateRoleResponse))
          as CreateRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateRoleResponse() / CreateRoleResponse.new instead')
  static CreateRoleResponse create() => CreateRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateRoleResponse._();
  @$core.override
  CreateRoleResponse createEmptyInstance() => CreateRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateRoleResponse>(
          CreateRoleResponse.$_createMessage);
  static CreateRoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Role get role => $_getN(0);
  @$pb.TagNumber(1)
  set role(Role value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRole() => $_has(0);
  @$pb.TagNumber(1)
  void clearRole() => $_clearField(1);
  @$pb.TagNumber(1)
  Role ensureRole() => $_ensure(0);
}

class UpdateRoleRequest extends $pb.GeneratedMessage {
  factory UpdateRoleRequest({
    $core.String? name,
    Role? role,
    $1.FieldMask? updateMask,
  }) {
    final result = UpdateRoleRequest._();
    if (name != null) result.name = name;
    if (role != null) result.role = role;
    if (updateMask != null) result.updateMask = updateMask;
    return result;
  }

  UpdateRoleRequest._();

  factory UpdateRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRoleRequest()..mergeFromBuffer(data, registry);
  factory UpdateRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateRoleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOM<Role>(2, _omitFieldNames ? '' : 'role',
        subBuilder: Role.$_createMessage)
    ..aOM<$1.FieldMask>(3, _omitFieldNames ? '' : 'updateMask',
        subBuilder: $1.FieldMask.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRoleRequest copyWith(void Function(UpdateRoleRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateRoleRequest))
          as UpdateRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateRoleRequest() / UpdateRoleRequest.new instead')
  static UpdateRoleRequest create() => UpdateRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateRoleRequest._();
  @$core.override
  UpdateRoleRequest createEmptyInstance() => UpdateRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateRoleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateRoleRequest>(
          UpdateRoleRequest.$_createMessage);
  static UpdateRoleRequest? _defaultInstance;

  /// Current name of the role.
  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  /// New values of the fields listed in update_mask.
  @$pb.TagNumber(2)
  Role get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(Role value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);
  @$pb.TagNumber(2)
  Role ensureRole() => $_ensure(1);

  /// Fields to change: "name", "description", "permissions",
  /// "all_permissions" (AAAdmin only).
  @$pb.TagNumber(3)
  $1.FieldMask get updateMask => $_getN(2);
  @$pb.TagNumber(3)
  set updateMask($1.FieldMask value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdateMask() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdateMask() => $_clearField(3);
  @$pb.TagNumber(3)
  $1.FieldMask ensureUpdateMask() => $_ensure(2);
}

class UpdateRoleResponse extends $pb.GeneratedMessage {
  factory UpdateRoleResponse({
    Role? role,
  }) {
    final result = UpdateRoleResponse._();
    if (role != null) result.role = role;
    return result;
  }

  UpdateRoleResponse._();

  factory UpdateRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRoleResponse()..mergeFromBuffer(data, registry);
  factory UpdateRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateRoleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateRoleResponse.$_createMessage)
    ..aOM<Role>(1, _omitFieldNames ? '' : 'role',
        subBuilder: Role.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRoleResponse copyWith(void Function(UpdateRoleResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateRoleResponse))
          as UpdateRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateRoleResponse() / UpdateRoleResponse.new instead')
  static UpdateRoleResponse create() => UpdateRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateRoleResponse._();
  @$core.override
  UpdateRoleResponse createEmptyInstance() => UpdateRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateRoleResponse>(
          UpdateRoleResponse.$_createMessage);
  static UpdateRoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Role get role => $_getN(0);
  @$pb.TagNumber(1)
  set role(Role value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRole() => $_has(0);
  @$pb.TagNumber(1)
  void clearRole() => $_clearField(1);
  @$pb.TagNumber(1)
  Role ensureRole() => $_ensure(0);
}

class DeleteRoleRequest extends $pb.GeneratedMessage {
  factory DeleteRoleRequest({
    $core.String? name,
    $core.bool? force,
  }) {
    final result = DeleteRoleRequest._();
    if (name != null) result.name = name;
    if (force != null) result.force = force;
    return result;
  }

  DeleteRoleRequest._();

  factory DeleteRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteRoleRequest()..mergeFromBuffer(data, registry);
  factory DeleteRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteRoleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DeleteRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOB(2, _omitFieldNames ? '' : 'force')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRoleRequest copyWith(void Function(DeleteRoleRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteRoleRequest))
          as DeleteRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteRoleRequest() / DeleteRoleRequest.new instead')
  static DeleteRoleRequest create() => DeleteRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteRoleRequest._();
  @$core.override
  DeleteRoleRequest createEmptyInstance() => DeleteRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteRoleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteRoleRequest>(
          DeleteRoleRequest.$_createMessage);
  static DeleteRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  /// Delete even when people have the role (they lose it at once).
  @$pb.TagNumber(2)
  $core.bool get force => $_getBF(1);
  @$pb.TagNumber(2)
  set force($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasForce() => $_has(1);
  @$pb.TagNumber(2)
  void clearForce() => $_clearField(2);
}

class DeleteRoleResponse extends $pb.GeneratedMessage {
  factory DeleteRoleResponse() => DeleteRoleResponse._();

  DeleteRoleResponse._();

  factory DeleteRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteRoleResponse()..mergeFromBuffer(data, registry);
  factory DeleteRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteRoleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DeleteRoleResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRoleResponse copyWith(void Function(DeleteRoleResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteRoleResponse))
          as DeleteRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteRoleResponse() / DeleteRoleResponse.new instead')
  static DeleteRoleResponse create() => DeleteRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteRoleResponse._();
  @$core.override
  DeleteRoleResponse createEmptyInstance() => DeleteRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteRoleResponse>(
          DeleteRoleResponse.$_createMessage);
  static DeleteRoleResponse? _defaultInstance;
}

/// RoleService manages AdminAxis roles (docs/architektura/plan-backendu.md,
/// section 7, "Uprawnienia – model RBAC"). Permissions are defined in code by
/// modules; roles are data: a name with the "AA" prefix and a set of
/// permissions. A user's permissions are the union of the permissions of all
/// their roles; a role is granted by membership in the directory group of the
/// same name.
///
/// Built-in roles cannot be deleted: SuperAdmin (account 0 only, never
/// assignable, not editable) and AAAdmin (editable by SuperAdmin only).
class RoleServiceApi {
  final $pb.RpcClient _client;

  RoleServiceApi(this._client);

  /// ListPermissions returns the permission catalogue, grouped by module.
  $async.Future<ListPermissionsResponse> listPermissions(
          $pb.ClientContext? ctx, ListPermissionsRequest request) =>
      _client.invoke<ListPermissionsResponse>(ctx, 'RoleService',
          'ListPermissions', request, ListPermissionsResponse());

  /// ListRoles returns all roles, built-in ones first.
  $async.Future<ListRolesResponse> listRoles(
          $pb.ClientContext? ctx, ListRolesRequest request) =>
      _client.invoke<ListRolesResponse>(
          ctx, 'RoleService', 'ListRoles', request, ListRolesResponse());

  /// GetRole returns one role by name.
  $async.Future<GetRoleResponse> getRole(
          $pb.ClientContext? ctx, GetRoleRequest request) =>
      _client.invoke<GetRoleResponse>(
          ctx, 'RoleService', 'GetRole', request, GetRoleResponse());

  /// CreateRole adds a role. The caller must have every permission it grants.
  $async.Future<CreateRoleResponse> createRole(
          $pb.ClientContext? ctx, CreateRoleRequest request) =>
      _client.invoke<CreateRoleResponse>(
          ctx, 'RoleService', 'CreateRole', request, CreateRoleResponse());

  /// UpdateRole changes the fields named in update_mask. The caller must have
  /// every permission the role grants before and after the change.
  $async.Future<UpdateRoleResponse> updateRole(
          $pb.ClientContext? ctx, UpdateRoleRequest request) =>
      _client.invoke<UpdateRoleResponse>(
          ctx, 'RoleService', 'UpdateRole', request, UpdateRoleResponse());

  /// DeleteRole removes a role; in the internal directory its group too.
  $async.Future<DeleteRoleResponse> deleteRole(
          $pb.ClientContext? ctx, DeleteRoleRequest request) =>
      _client.invoke<DeleteRoleResponse>(
          ctx, 'RoleService', 'DeleteRole', request, DeleteRoleResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
