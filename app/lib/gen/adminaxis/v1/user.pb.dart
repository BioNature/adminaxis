// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/duration.pb.dart'
    as $2;
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart'
    as $1;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// User is a user account. It never carries a password or its hash.
class User extends $pb.GeneratedMessage {
  factory User({
    $core.String? username,
    $core.String? displayName,
    $core.String? email,
    $0.Timestamp? createTime,
    $core.Iterable<$core.String>? roles,
    $core.bool? accountZero,
    $core.Iterable<$core.String>? undefinedRoleGroups,
    $core.bool? disabled,
    $core.Iterable<$core.String>? permissions,
    $core.String? directoryId,
    $core.String? givenName,
    $core.String? surname,
    $core.String? mobile,
    $core.String? title,
    $core.String? department,
    $core.String? company,
    $core.bool? passwordMustChange,
  }) {
    final result = User._();
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (email != null) result.email = email;
    if (createTime != null) result.createTime = createTime;
    if (roles != null) result.roles.addAll(roles);
    if (accountZero != null) result.accountZero = accountZero;
    if (undefinedRoleGroups != null)
      result.undefinedRoleGroups.addAll(undefinedRoleGroups);
    if (disabled != null) result.disabled = disabled;
    if (permissions != null) result.permissions.addAll(permissions);
    if (directoryId != null) result.directoryId = directoryId;
    if (givenName != null) result.givenName = givenName;
    if (surname != null) result.surname = surname;
    if (mobile != null) result.mobile = mobile;
    if (title != null) result.title = title;
    if (department != null) result.department = department;
    if (company != null) result.company = company;
    if (passwordMustChange != null)
      result.passwordMustChange = passwordMustChange;
    return result;
  }

  User._();

  factory User.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      User()..mergeFromBuffer(data, registry);
  factory User.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      User()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'User',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: User.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..aOM<$0.Timestamp>(4, _omitFieldNames ? '' : 'createTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..pPS(5, _omitFieldNames ? '' : 'roles')
    ..aOB(6, _omitFieldNames ? '' : 'accountZero')
    ..pPS(7, _omitFieldNames ? '' : 'undefinedRoleGroups')
    ..aOB(8, _omitFieldNames ? '' : 'disabled')
    ..pPS(9, _omitFieldNames ? '' : 'permissions')
    ..aOS(10, _omitFieldNames ? '' : 'directoryId')
    ..aOS(11, _omitFieldNames ? '' : 'givenName')
    ..aOS(12, _omitFieldNames ? '' : 'surname')
    ..aOS(13, _omitFieldNames ? '' : 'mobile')
    ..aOS(14, _omitFieldNames ? '' : 'title')
    ..aOS(15, _omitFieldNames ? '' : 'department')
    ..aOS(16, _omitFieldNames ? '' : 'company')
    ..aOB(17, _omitFieldNames ? '' : 'passwordMustChange')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User copyWith(void Function(User) updates) =>
      super.copyWith((message) => updates(message as User)) as User;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use User() / User.new instead')
  static User create() => User._();
  static $pb.GeneratedMessage $_createMessage() => User._();
  @$core.override
  User createEmptyInstance() => User._();
  @$core.pragma('dart2js:noInline')
  static User getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<User>(User.$_createMessage);
  static User? _defaultInstance;

  /// Login name, e.g. "admin". Lowercase letters, digits, ".", "_" and "-".
  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// Human-readable name, e.g. "Jan Kowalski".
  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  /// Optional e-mail address.
  @$pb.TagNumber(3)
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);

  /// When the account was created.
  @$pb.TagNumber(4)
  $0.Timestamp get createTime => $_getN(3);
  @$pb.TagNumber(4)
  set createTime($0.Timestamp value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCreateTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearCreateTime() => $_clearField(4);
  @$pb.TagNumber(4)
  $0.Timestamp ensureCreateTime() => $_ensure(3);

  /// AdminAxis roles, e.g. "AAAdmin": directory groups of the same name that
  /// have a role definition (see RoleService). A user without roles is only
  /// visible and cannot log in.
  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get roles => $_getList(4);

  /// True for account 0: the built-in administrator from the internal
  /// directory (role SuperAdmin). It can always log in and has every
  /// permission.
  @$pb.TagNumber(6)
  $core.bool get accountZero => $_getBF(5);
  @$pb.TagNumber(6)
  set accountZero($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAccountZero() => $_has(5);
  @$pb.TagNumber(6)
  void clearAccountZero() => $_clearField(6);

  /// Directory groups with the "AA" prefix that have no role definition in
  /// AdminAxis yet. They grant nothing; shown as a warning.
  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get undefinedRoleGroups => $_getList(6);

  /// Disabled in the user directory: visible, but cannot log in.
  @$pb.TagNumber(8)
  $core.bool get disabled => $_getBF(7);
  @$pb.TagNumber(8)
  set disabled($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDisabled() => $_has(7);
  @$pb.TagNumber(8)
  void clearDisabled() => $_clearField(8);

  /// Output only. Permissions the user's roles give (all of them for
  /// SuperAdmin and AAAdmin), e.g. "users.view".
  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get permissions => $_getList(8);

  /// Output only. Permanent id of the account in an external directory
  /// (objectGUID in Active Directory); empty in the internal one.
  @$pb.TagNumber(10)
  $core.String get directoryId => $_getSZ(9);
  @$pb.TagNumber(10)
  set directoryId($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDirectoryId() => $_has(9);
  @$pb.TagNumber(10)
  void clearDirectoryId() => $_clearField(10);

  /// Contact and organisation details from the user directory. Active
  /// Directory: givenName, sn, mobile, title, department, company; OpenLDAP:
  /// givenName, sn, mobile, title, ou (department), o (company). Empty when
  /// not filled in.
  @$pb.TagNumber(11)
  $core.String get givenName => $_getSZ(10);
  @$pb.TagNumber(11)
  set givenName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasGivenName() => $_has(10);
  @$pb.TagNumber(11)
  void clearGivenName() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get surname => $_getSZ(11);
  @$pb.TagNumber(12)
  set surname($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasSurname() => $_has(11);
  @$pb.TagNumber(12)
  void clearSurname() => $_clearField(12);

  /// Mobile phone number.
  @$pb.TagNumber(13)
  $core.String get mobile => $_getSZ(12);
  @$pb.TagNumber(13)
  set mobile($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasMobile() => $_has(12);
  @$pb.TagNumber(13)
  void clearMobile() => $_clearField(13);

  /// Job title, e.g. "Księgowa".
  @$pb.TagNumber(14)
  $core.String get title => $_getSZ(13);
  @$pb.TagNumber(14)
  set title($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasTitle() => $_has(13);
  @$pb.TagNumber(14)
  void clearTitle() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get department => $_getSZ(14);
  @$pb.TagNumber(15)
  set department($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasDepartment() => $_has(14);
  @$pb.TagNumber(15)
  void clearDepartment() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get company => $_getSZ(15);
  @$pb.TagNumber(16)
  set company($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCompany() => $_has(15);
  @$pb.TagNumber(16)
  void clearCompany() => $_clearField(16);

  /// Output only. The password is temporary (set by an administrator): the
  /// person must change it at the next login.
  @$pb.TagNumber(17)
  $core.bool get passwordMustChange => $_getBF(16);
  @$pb.TagNumber(17)
  set passwordMustChange($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasPasswordMustChange() => $_has(16);
  @$pb.TagNumber(17)
  void clearPasswordMustChange() => $_clearField(17);
}

class ListUsersRequest extends $pb.GeneratedMessage {
  factory ListUsersRequest() => ListUsersRequest._();

  ListUsersRequest._();

  factory ListUsersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUsersRequest()..mergeFromBuffer(data, registry);
  factory ListUsersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUsersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUsersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListUsersRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUsersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUsersRequest copyWith(void Function(ListUsersRequest) updates) =>
      super.copyWith((message) => updates(message as ListUsersRequest))
          as ListUsersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListUsersRequest() / ListUsersRequest.new instead')
  static ListUsersRequest create() => ListUsersRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListUsersRequest._();
  @$core.override
  ListUsersRequest createEmptyInstance() => ListUsersRequest._();
  @$core.pragma('dart2js:noInline')
  static ListUsersRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListUsersRequest>(
          ListUsersRequest.$_createMessage);
  static ListUsersRequest? _defaultInstance;
}

class ListUsersResponse extends $pb.GeneratedMessage {
  factory ListUsersResponse({
    $core.Iterable<User>? users,
    $core.bool? directoryUnavailable,
  }) {
    final result = ListUsersResponse._();
    if (users != null) result.users.addAll(users);
    if (directoryUnavailable != null)
      result.directoryUnavailable = directoryUnavailable;
    return result;
  }

  ListUsersResponse._();

  factory ListUsersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUsersResponse()..mergeFromBuffer(data, registry);
  factory ListUsersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUsersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUsersResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListUsersResponse.$_createMessage)
    ..pPM<User>(1, _omitFieldNames ? '' : 'users',
        subBuilder: User.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'directoryUnavailable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUsersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUsersResponse copyWith(void Function(ListUsersResponse) updates) =>
      super.copyWith((message) => updates(message as ListUsersResponse))
          as ListUsersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListUsersResponse() / ListUsersResponse.new instead')
  static ListUsersResponse create() => ListUsersResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListUsersResponse._();
  @$core.override
  ListUsersResponse createEmptyInstance() => ListUsersResponse._();
  @$core.pragma('dart2js:noInline')
  static ListUsersResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListUsersResponse>(
          ListUsersResponse.$_createMessage);
  static ListUsersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<User> get users => $_getList(0);

  /// The external directory did not answer: users holds only account 0.
  @$pb.TagNumber(2)
  $core.bool get directoryUnavailable => $_getBF(1);
  @$pb.TagNumber(2)
  set directoryUnavailable($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDirectoryUnavailable() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirectoryUnavailable() => $_clearField(2);
}

class GetUserRequest extends $pb.GeneratedMessage {
  factory GetUserRequest({
    $core.String? username,
  }) {
    final result = GetUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  GetUserRequest._();

  factory GetUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserRequest()..mergeFromBuffer(data, registry);
  factory GetUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserRequest copyWith(void Function(GetUserRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserRequest))
          as GetUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetUserRequest() / GetUserRequest.new instead')
  static GetUserRequest create() => GetUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetUserRequest._();
  @$core.override
  GetUserRequest createEmptyInstance() => GetUserRequest._();
  @$core.pragma('dart2js:noInline')
  static GetUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetUserRequest>(
          GetUserRequest.$_createMessage);
  static GetUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class GetUserResponse extends $pb.GeneratedMessage {
  factory GetUserResponse({
    User? user,
  }) {
    final result = GetUserResponse._();
    if (user != null) result.user = user;
    return result;
  }

  GetUserResponse._();

  factory GetUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserResponse()..mergeFromBuffer(data, registry);
  factory GetUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetUserResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserResponse copyWith(void Function(GetUserResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserResponse))
          as GetUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetUserResponse() / GetUserResponse.new instead')
  static GetUserResponse create() => GetUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetUserResponse._();
  @$core.override
  GetUserResponse createEmptyInstance() => GetUserResponse._();
  @$core.pragma('dart2js:noInline')
  static GetUserResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetUserResponse>(
          GetUserResponse.$_createMessage);
  static GetUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class CreateUserRequest extends $pb.GeneratedMessage {
  factory CreateUserRequest({
    $core.String? username,
    $core.String? displayName,
    $core.String? email,
    $core.String? password,
    $core.Iterable<$core.String>? roles,
    $core.String? givenName,
    $core.String? surname,
    $core.String? mobile,
    $core.String? title,
    $core.String? department,
    $core.String? company,
    $core.String? container,
    $core.bool? noRole,
  }) {
    final result = CreateUserRequest._();
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (roles != null) result.roles.addAll(roles);
    if (givenName != null) result.givenName = givenName;
    if (surname != null) result.surname = surname;
    if (mobile != null) result.mobile = mobile;
    if (title != null) result.title = title;
    if (department != null) result.department = department;
    if (company != null) result.company = company;
    if (container != null) result.container = container;
    if (noRole != null) result.noRole = noRole;
    return result;
  }

  CreateUserRequest._();

  factory CreateUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserRequest()..mergeFromBuffer(data, registry);
  factory CreateUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..aOS(4, _omitFieldNames ? '' : 'password')
    ..pPS(5, _omitFieldNames ? '' : 'roles')
    ..aOS(6, _omitFieldNames ? '' : 'givenName')
    ..aOS(7, _omitFieldNames ? '' : 'surname')
    ..aOS(8, _omitFieldNames ? '' : 'mobile')
    ..aOS(9, _omitFieldNames ? '' : 'title')
    ..aOS(10, _omitFieldNames ? '' : 'department')
    ..aOS(11, _omitFieldNames ? '' : 'company')
    ..aOS(12, _omitFieldNames ? '' : 'container')
    ..aOB(13, _omitFieldNames ? '' : 'noRole')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserRequest copyWith(void Function(CreateUserRequest) updates) =>
      super.copyWith((message) => updates(message as CreateUserRequest))
          as CreateUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateUserRequest() / CreateUserRequest.new instead')
  static CreateUserRequest create() => CreateUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateUserRequest._();
  @$core.override
  CreateUserRequest createEmptyInstance() => CreateUserRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateUserRequest>(
          CreateUserRequest.$_createMessage);
  static CreateUserRequest? _defaultInstance;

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

  /// Required, as are given_name and surname – unless e-mail addresses are
  /// made automatically (DirectorySettings.email_pattern): then empty means
  /// the made one, e.g. login@domain.
  @$pb.TagNumber(3)
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);

  /// Initial password, at least 12 characters.
  @$pb.TagNumber(4)
  $core.String get password => $_getSZ(3);
  @$pb.TagNumber(4)
  set password($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPassword() => $_has(3);
  @$pb.TagNumber(4)
  void clearPassword() => $_clearField(4);

  /// AdminAxis roles to grant, e.g. "AARegistrar". Empty: the account is
  /// created but cannot log in to AdminAxis. AAAdmin can be granted only by
  /// SuperAdmin; other roles only by someone who has all their permissions.
  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get roles => $_getList(4);

  /// Details, as in User; given_name and surname are required.
  /// display_name defaults to "given_name surname".
  @$pb.TagNumber(6)
  $core.String get givenName => $_getSZ(5);
  @$pb.TagNumber(6)
  set givenName($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGivenName() => $_has(5);
  @$pb.TagNumber(6)
  void clearGivenName() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get surname => $_getSZ(6);
  @$pb.TagNumber(7)
  set surname($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSurname() => $_has(6);
  @$pb.TagNumber(7)
  void clearSurname() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get mobile => $_getSZ(7);
  @$pb.TagNumber(8)
  set mobile($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMobile() => $_has(7);
  @$pb.TagNumber(8)
  void clearMobile() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get title => $_getSZ(8);
  @$pb.TagNumber(9)
  set title($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTitle() => $_has(8);
  @$pb.TagNumber(9)
  void clearTitle() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get department => $_getSZ(9);
  @$pb.TagNumber(10)
  set department($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDepartment() => $_has(9);
  @$pb.TagNumber(10)
  void clearDepartment() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get company => $_getSZ(10);
  @$pb.TagNumber(11)
  set company($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCompany() => $_has(10);
  @$pb.TagNumber(11)
  void clearCompany() => $_clearField(11);

  /// Active Directory: organizational unit inside the start branch, as a
  /// path from it, e.g. "Księgowość" or "Kadry/Płace" (see
  /// ListUserContainers). Empty: directly in the start branch.
  @$pb.TagNumber(12)
  $core.String get container => $_getSZ(11);
  @$pb.TagNumber(12)
  set container($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasContainer() => $_has(11);
  @$pb.TagNumber(12)
  void clearContainer() => $_clearField(12);

  /// Without roles the account gets the built-in self-service role AAUser;
  /// no_role creates it without any role (visible, cannot log in).
  @$pb.TagNumber(13)
  $core.bool get noRole => $_getBF(12);
  @$pb.TagNumber(13)
  set noRole($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasNoRole() => $_has(12);
  @$pb.TagNumber(13)
  void clearNoRole() => $_clearField(13);
}

class CreateUserResponse extends $pb.GeneratedMessage {
  factory CreateUserResponse({
    User? user,
  }) {
    final result = CreateUserResponse._();
    if (user != null) result.user = user;
    return result;
  }

  CreateUserResponse._();

  factory CreateUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserResponse()..mergeFromBuffer(data, registry);
  factory CreateUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateUserResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserResponse copyWith(void Function(CreateUserResponse) updates) =>
      super.copyWith((message) => updates(message as CreateUserResponse))
          as CreateUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateUserResponse() / CreateUserResponse.new instead')
  static CreateUserResponse create() => CreateUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateUserResponse._();
  @$core.override
  CreateUserResponse createEmptyInstance() => CreateUserResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateUserResponse>(
          CreateUserResponse.$_createMessage);
  static CreateUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class UpdateUserRolesRequest extends $pb.GeneratedMessage {
  factory UpdateUserRolesRequest({
    $core.String? username,
    $core.Iterable<$core.String>? roles,
  }) {
    final result = UpdateUserRolesRequest._();
    if (username != null) result.username = username;
    if (roles != null) result.roles.addAll(roles);
    return result;
  }

  UpdateUserRolesRequest._();

  factory UpdateUserRolesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRolesRequest()..mergeFromBuffer(data, registry);
  factory UpdateUserRolesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRolesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserRolesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateUserRolesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..pPS(2, _omitFieldNames ? '' : 'roles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRolesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRolesRequest copyWith(
          void Function(UpdateUserRolesRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateUserRolesRequest))
          as UpdateUserRolesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateUserRolesRequest() / UpdateUserRolesRequest.new instead')
  static UpdateUserRolesRequest create() => UpdateUserRolesRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserRolesRequest._();
  @$core.override
  UpdateUserRolesRequest createEmptyInstance() => UpdateUserRolesRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserRolesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserRolesRequest>(
          UpdateUserRolesRequest.$_createMessage);
  static UpdateUserRolesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// The complete new set of roles; empty removes all of them. The same
  /// rules as in CreateUserRequest.roles apply to roles added and removed.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get roles => $_getList(1);
}

class UpdateUserRolesResponse extends $pb.GeneratedMessage {
  factory UpdateUserRolesResponse({
    User? user,
  }) {
    final result = UpdateUserRolesResponse._();
    if (user != null) result.user = user;
    return result;
  }

  UpdateUserRolesResponse._();

  factory UpdateUserRolesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRolesResponse()..mergeFromBuffer(data, registry);
  factory UpdateUserRolesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRolesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserRolesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateUserRolesResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRolesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRolesResponse copyWith(
          void Function(UpdateUserRolesResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateUserRolesResponse))
          as UpdateUserRolesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateUserRolesResponse() / UpdateUserRolesResponse.new instead')
  static UpdateUserRolesResponse create() => UpdateUserRolesResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserRolesResponse._();
  @$core.override
  UpdateUserRolesResponse createEmptyInstance() => UpdateUserRolesResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserRolesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserRolesResponse>(
          UpdateUserRolesResponse.$_createMessage);
  static UpdateUserRolesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class UpdateUserRequest extends $pb.GeneratedMessage {
  factory UpdateUserRequest({
    $core.String? username,
    User? user,
    $1.FieldMask? updateMask,
  }) {
    final result = UpdateUserRequest._();
    if (username != null) result.username = username;
    if (user != null) result.user = user;
    if (updateMask != null) result.updateMask = updateMask;
    return result;
  }

  UpdateUserRequest._();

  factory UpdateUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRequest()..mergeFromBuffer(data, registry);
  factory UpdateUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOM<User>(2, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..aOM<$1.FieldMask>(3, _omitFieldNames ? '' : 'updateMask',
        subBuilder: $1.FieldMask.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRequest copyWith(void Function(UpdateUserRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateUserRequest))
          as UpdateUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateUserRequest() / UpdateUserRequest.new instead')
  static UpdateUserRequest create() => UpdateUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserRequest._();
  @$core.override
  UpdateUserRequest createEmptyInstance() => UpdateUserRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateUserRequest>(
          UpdateUserRequest.$_createMessage);
  static UpdateUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// New values of the fields listed in update_mask.
  @$pb.TagNumber(2)
  User get user => $_getN(1);
  @$pb.TagNumber(2)
  set user(User value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUser() => $_has(1);
  @$pb.TagNumber(2)
  void clearUser() => $_clearField(2);
  @$pb.TagNumber(2)
  User ensureUser() => $_ensure(1);

  /// Fields to change: "display_name", "given_name", "surname", "email",
  /// "mobile", "title", "department", "company". An empty value clears the
  /// field (display_name cannot be cleared).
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

class UpdateUserResponse extends $pb.GeneratedMessage {
  factory UpdateUserResponse({
    User? user,
  }) {
    final result = UpdateUserResponse._();
    if (user != null) result.user = user;
    return result;
  }

  UpdateUserResponse._();

  factory UpdateUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserResponse()..mergeFromBuffer(data, registry);
  factory UpdateUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateUserResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserResponse copyWith(void Function(UpdateUserResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateUserResponse))
          as UpdateUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateUserResponse() / UpdateUserResponse.new instead')
  static UpdateUserResponse create() => UpdateUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserResponse._();
  @$core.override
  UpdateUserResponse createEmptyInstance() => UpdateUserResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserResponse>(
          UpdateUserResponse.$_createMessage);
  static UpdateUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class ResetUserPasswordRequest extends $pb.GeneratedMessage {
  factory ResetUserPasswordRequest({
    $core.String? username,
    $core.String? password,
    $core.bool? permanent,
  }) {
    final result = ResetUserPasswordRequest._();
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    if (permanent != null) result.permanent = permanent;
    return result;
  }

  ResetUserPasswordRequest._();

  factory ResetUserPasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetUserPasswordRequest()..mergeFromBuffer(data, registry);
  factory ResetUserPasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetUserPasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResetUserPasswordRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ResetUserPasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOB(3, _omitFieldNames ? '' : 'permanent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetUserPasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetUserPasswordRequest copyWith(
          void Function(ResetUserPasswordRequest) updates) =>
      super.copyWith((message) => updates(message as ResetUserPasswordRequest))
          as ResetUserPasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResetUserPasswordRequest() / ResetUserPasswordRequest.new instead')
  static ResetUserPasswordRequest create() => ResetUserPasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResetUserPasswordRequest._();
  @$core.override
  ResetUserPasswordRequest createEmptyInstance() =>
      ResetUserPasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static ResetUserPasswordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResetUserPasswordRequest>(
          ResetUserPasswordRequest.$_createMessage);
  static ResetUserPasswordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// The new password.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  /// Must be true: the password is the person's own, no change is required
  /// at the next login (in Active Directory pwdLastSet is not reset to 0).
  @$pb.TagNumber(3)
  $core.bool get permanent => $_getBF(2);
  @$pb.TagNumber(3)
  set permanent($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPermanent() => $_has(2);
  @$pb.TagNumber(3)
  void clearPermanent() => $_clearField(3);
}

class ResetUserPasswordResponse extends $pb.GeneratedMessage {
  factory ResetUserPasswordResponse() => ResetUserPasswordResponse._();

  ResetUserPasswordResponse._();

  factory ResetUserPasswordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetUserPasswordResponse()..mergeFromBuffer(data, registry);
  factory ResetUserPasswordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetUserPasswordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResetUserPasswordResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ResetUserPasswordResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetUserPasswordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetUserPasswordResponse copyWith(
          void Function(ResetUserPasswordResponse) updates) =>
      super.copyWith((message) => updates(message as ResetUserPasswordResponse))
          as ResetUserPasswordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResetUserPasswordResponse() / ResetUserPasswordResponse.new instead')
  static ResetUserPasswordResponse create() => ResetUserPasswordResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResetUserPasswordResponse._();
  @$core.override
  ResetUserPasswordResponse createEmptyInstance() =>
      ResetUserPasswordResponse._();
  @$core.pragma('dart2js:noInline')
  static ResetUserPasswordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResetUserPasswordResponse>(
          ResetUserPasswordResponse.$_createMessage);
  static ResetUserPasswordResponse? _defaultInstance;
}

class DisableUserRequest extends $pb.GeneratedMessage {
  factory DisableUserRequest({
    $core.String? username,
  }) {
    final result = DisableUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  DisableUserRequest._();

  factory DisableUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisableUserRequest()..mergeFromBuffer(data, registry);
  factory DisableUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisableUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisableUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DisableUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisableUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisableUserRequest copyWith(void Function(DisableUserRequest) updates) =>
      super.copyWith((message) => updates(message as DisableUserRequest))
          as DisableUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisableUserRequest() / DisableUserRequest.new instead')
  static DisableUserRequest create() => DisableUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => DisableUserRequest._();
  @$core.override
  DisableUserRequest createEmptyInstance() => DisableUserRequest._();
  @$core.pragma('dart2js:noInline')
  static DisableUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DisableUserRequest>(
          DisableUserRequest.$_createMessage);
  static DisableUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class DisableUserResponse extends $pb.GeneratedMessage {
  factory DisableUserResponse({
    User? user,
  }) {
    final result = DisableUserResponse._();
    if (user != null) result.user = user;
    return result;
  }

  DisableUserResponse._();

  factory DisableUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisableUserResponse()..mergeFromBuffer(data, registry);
  factory DisableUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisableUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisableUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DisableUserResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisableUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisableUserResponse copyWith(void Function(DisableUserResponse) updates) =>
      super.copyWith((message) => updates(message as DisableUserResponse))
          as DisableUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DisableUserResponse() / DisableUserResponse.new instead')
  static DisableUserResponse create() => DisableUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => DisableUserResponse._();
  @$core.override
  DisableUserResponse createEmptyInstance() => DisableUserResponse._();
  @$core.pragma('dart2js:noInline')
  static DisableUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DisableUserResponse>(
          DisableUserResponse.$_createMessage);
  static DisableUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class EnableUserRequest extends $pb.GeneratedMessage {
  factory EnableUserRequest({
    $core.String? username,
  }) {
    final result = EnableUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  EnableUserRequest._();

  factory EnableUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnableUserRequest()..mergeFromBuffer(data, registry);
  factory EnableUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnableUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnableUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: EnableUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnableUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnableUserRequest copyWith(void Function(EnableUserRequest) updates) =>
      super.copyWith((message) => updates(message as EnableUserRequest))
          as EnableUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnableUserRequest() / EnableUserRequest.new instead')
  static EnableUserRequest create() => EnableUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => EnableUserRequest._();
  @$core.override
  EnableUserRequest createEmptyInstance() => EnableUserRequest._();
  @$core.pragma('dart2js:noInline')
  static EnableUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EnableUserRequest>(
          EnableUserRequest.$_createMessage);
  static EnableUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class EnableUserResponse extends $pb.GeneratedMessage {
  factory EnableUserResponse({
    User? user,
  }) {
    final result = EnableUserResponse._();
    if (user != null) result.user = user;
    return result;
  }

  EnableUserResponse._();

  factory EnableUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnableUserResponse()..mergeFromBuffer(data, registry);
  factory EnableUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnableUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnableUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: EnableUserResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnableUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnableUserResponse copyWith(void Function(EnableUserResponse) updates) =>
      super.copyWith((message) => updates(message as EnableUserResponse))
          as EnableUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnableUserResponse() / EnableUserResponse.new instead')
  static EnableUserResponse create() => EnableUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => EnableUserResponse._();
  @$core.override
  EnableUserResponse createEmptyInstance() => EnableUserResponse._();
  @$core.pragma('dart2js:noInline')
  static EnableUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EnableUserResponse>(
          EnableUserResponse.$_createMessage);
  static EnableUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class DeleteUserRequest extends $pb.GeneratedMessage {
  factory DeleteUserRequest({
    $core.String? username,
  }) {
    final result = DeleteUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  DeleteUserRequest._();

  factory DeleteUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteUserRequest()..mergeFromBuffer(data, registry);
  factory DeleteUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DeleteUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteUserRequest copyWith(void Function(DeleteUserRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteUserRequest))
          as DeleteUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteUserRequest() / DeleteUserRequest.new instead')
  static DeleteUserRequest create() => DeleteUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteUserRequest._();
  @$core.override
  DeleteUserRequest createEmptyInstance() => DeleteUserRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteUserRequest>(
          DeleteUserRequest.$_createMessage);
  static DeleteUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class DeleteUserResponse extends $pb.GeneratedMessage {
  factory DeleteUserResponse() => DeleteUserResponse._();

  DeleteUserResponse._();

  factory DeleteUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteUserResponse()..mergeFromBuffer(data, registry);
  factory DeleteUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: DeleteUserResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteUserResponse copyWith(void Function(DeleteUserResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteUserResponse))
          as DeleteUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteUserResponse() / DeleteUserResponse.new instead')
  static DeleteUserResponse create() => DeleteUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteUserResponse._();
  @$core.override
  DeleteUserResponse createEmptyInstance() => DeleteUserResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteUserResponse>(
          DeleteUserResponse.$_createMessage);
  static DeleteUserResponse? _defaultInstance;
}

class GetPasswordPolicyRequest extends $pb.GeneratedMessage {
  factory GetPasswordPolicyRequest() => GetPasswordPolicyRequest._();

  GetPasswordPolicyRequest._();

  factory GetPasswordPolicyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordPolicyRequest()..mergeFromBuffer(data, registry);
  factory GetPasswordPolicyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordPolicyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordPolicyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordPolicyRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordPolicyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordPolicyRequest copyWith(
          void Function(GetPasswordPolicyRequest) updates) =>
      super.copyWith((message) => updates(message as GetPasswordPolicyRequest))
          as GetPasswordPolicyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordPolicyRequest() / GetPasswordPolicyRequest.new instead')
  static GetPasswordPolicyRequest create() => GetPasswordPolicyRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetPasswordPolicyRequest._();
  @$core.override
  GetPasswordPolicyRequest createEmptyInstance() =>
      GetPasswordPolicyRequest._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordPolicyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordPolicyRequest>(
          GetPasswordPolicyRequest.$_createMessage);
  static GetPasswordPolicyRequest? _defaultInstance;
}

class GetPasswordPolicyResponse extends $pb.GeneratedMessage {
  factory GetPasswordPolicyResponse({
    $core.int? minLength,
    $core.bool? complexity,
    $core.int? history,
    $2.Duration? minAge,
  }) {
    final result = GetPasswordPolicyResponse._();
    if (minLength != null) result.minLength = minLength;
    if (complexity != null) result.complexity = complexity;
    if (history != null) result.history = history;
    if (minAge != null) result.minAge = minAge;
    return result;
  }

  GetPasswordPolicyResponse._();

  factory GetPasswordPolicyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordPolicyResponse()..mergeFromBuffer(data, registry);
  factory GetPasswordPolicyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPasswordPolicyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPasswordPolicyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetPasswordPolicyResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'minLength')
    ..aOB(2, _omitFieldNames ? '' : 'complexity')
    ..aI(3, _omitFieldNames ? '' : 'history')
    ..aOM<$2.Duration>(4, _omitFieldNames ? '' : 'minAge',
        subBuilder: $2.Duration.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordPolicyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPasswordPolicyResponse copyWith(
          void Function(GetPasswordPolicyResponse) updates) =>
      super.copyWith((message) => updates(message as GetPasswordPolicyResponse))
          as GetPasswordPolicyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPasswordPolicyResponse() / GetPasswordPolicyResponse.new instead')
  static GetPasswordPolicyResponse create() => GetPasswordPolicyResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetPasswordPolicyResponse._();
  @$core.override
  GetPasswordPolicyResponse createEmptyInstance() =>
      GetPasswordPolicyResponse._();
  @$core.pragma('dart2js:noInline')
  static GetPasswordPolicyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPasswordPolicyResponse>(
          GetPasswordPolicyResponse.$_createMessage);
  static GetPasswordPolicyResponse? _defaultInstance;

  /// Minimum number of characters (the larger of AdminAxis's and the
  /// domain's).
  @$pb.TagNumber(1)
  $core.int get minLength => $_getIZ(0);
  @$pb.TagNumber(1)
  set minLength($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinLength() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinLength() => $_clearField(1);

  /// Active Directory complexity rule: characters from three of: uppercase,
  /// lowercase, digits, other; and not containing the login or name.
  @$pb.TagNumber(2)
  $core.bool get complexity => $_getBF(1);
  @$pb.TagNumber(2)
  set complexity($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasComplexity() => $_has(1);
  @$pb.TagNumber(2)
  void clearComplexity() => $_clearField(2);

  /// How many previous passwords cannot be reused (domain policy; 0 if none).
  @$pb.TagNumber(3)
  $core.int get history => $_getIZ(2);
  @$pb.TagNumber(3)
  set history($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHistory() => $_has(2);
  @$pb.TagNumber(3)
  void clearHistory() => $_clearField(3);

  /// How long after a change the person cannot change it again (domain
  /// policy "minimum password age"; 0 if none). Does not apply to a reset
  /// by an administrator nor to a temporary password.
  @$pb.TagNumber(4)
  $2.Duration get minAge => $_getN(3);
  @$pb.TagNumber(4)
  set minAge($2.Duration value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasMinAge() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinAge() => $_clearField(4);
  @$pb.TagNumber(4)
  $2.Duration ensureMinAge() => $_ensure(3);
}

class ListUserContainersRequest extends $pb.GeneratedMessage {
  factory ListUserContainersRequest() => ListUserContainersRequest._();

  ListUserContainersRequest._();

  factory ListUserContainersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUserContainersRequest()..mergeFromBuffer(data, registry);
  factory ListUserContainersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUserContainersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUserContainersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListUserContainersRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUserContainersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUserContainersRequest copyWith(
          void Function(ListUserContainersRequest) updates) =>
      super.copyWith((message) => updates(message as ListUserContainersRequest))
          as ListUserContainersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListUserContainersRequest() / ListUserContainersRequest.new instead')
  static ListUserContainersRequest create() => ListUserContainersRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListUserContainersRequest._();
  @$core.override
  ListUserContainersRequest createEmptyInstance() =>
      ListUserContainersRequest._();
  @$core.pragma('dart2js:noInline')
  static ListUserContainersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListUserContainersRequest>(
          ListUserContainersRequest.$_createMessage);
  static ListUserContainersRequest? _defaultInstance;
}

class ListUserContainersResponse extends $pb.GeneratedMessage {
  factory ListUserContainersResponse({
    $core.Iterable<$core.String>? containers,
  }) {
    final result = ListUserContainersResponse._();
    if (containers != null) result.containers.addAll(containers);
    return result;
  }

  ListUserContainersResponse._();

  factory ListUserContainersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUserContainersResponse()..mergeFromBuffer(data, registry);
  factory ListUserContainersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUserContainersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUserContainersResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListUserContainersResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'containers')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUserContainersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUserContainersResponse copyWith(
          void Function(ListUserContainersResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListUserContainersResponse))
          as ListUserContainersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListUserContainersResponse() / ListUserContainersResponse.new instead')
  static ListUserContainersResponse create() => ListUserContainersResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListUserContainersResponse._();
  @$core.override
  ListUserContainersResponse createEmptyInstance() =>
      ListUserContainersResponse._();
  @$core.pragma('dart2js:noInline')
  static ListUserContainersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListUserContainersResponse>(
          ListUserContainersResponse.$_createMessage);
  static ListUserContainersResponse? _defaultInstance;

  /// Paths from the start branch, e.g. "Księgowość", "Kadry/Płace".
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get containers => $_getList(0);
}

class UpdateMyProfileRequest extends $pb.GeneratedMessage {
  factory UpdateMyProfileRequest({
    User? user,
    $1.FieldMask? updateMask,
  }) {
    final result = UpdateMyProfileRequest._();
    if (user != null) result.user = user;
    if (updateMask != null) result.updateMask = updateMask;
    return result;
  }

  UpdateMyProfileRequest._();

  factory UpdateMyProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMyProfileRequest()..mergeFromBuffer(data, registry);
  factory UpdateMyProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMyProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMyProfileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateMyProfileRequest.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..aOM<$1.FieldMask>(2, _omitFieldNames ? '' : 'updateMask',
        subBuilder: $1.FieldMask.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileRequest copyWith(
          void Function(UpdateMyProfileRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateMyProfileRequest))
          as UpdateMyProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateMyProfileRequest() / UpdateMyProfileRequest.new instead')
  static UpdateMyProfileRequest create() => UpdateMyProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateMyProfileRequest._();
  @$core.override
  UpdateMyProfileRequest createEmptyInstance() => UpdateMyProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMyProfileRequest>(
          UpdateMyProfileRequest.$_createMessage);
  static UpdateMyProfileRequest? _defaultInstance;

  /// Only the fields named in update_mask are read.
  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);

  @$pb.TagNumber(2)
  $1.FieldMask get updateMask => $_getN(1);
  @$pb.TagNumber(2)
  set updateMask($1.FieldMask value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateMask() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateMask() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.FieldMask ensureUpdateMask() => $_ensure(1);
}

class UpdateMyProfileResponse extends $pb.GeneratedMessage {
  factory UpdateMyProfileResponse({
    User? user,
  }) {
    final result = UpdateMyProfileResponse._();
    if (user != null) result.user = user;
    return result;
  }

  UpdateMyProfileResponse._();

  factory UpdateMyProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMyProfileResponse()..mergeFromBuffer(data, registry);
  factory UpdateMyProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateMyProfileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMyProfileResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: UpdateMyProfileResponse.$_createMessage)
    ..aOM<User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMyProfileResponse copyWith(
          void Function(UpdateMyProfileResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateMyProfileResponse))
          as UpdateMyProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateMyProfileResponse() / UpdateMyProfileResponse.new instead')
  static UpdateMyProfileResponse create() => UpdateMyProfileResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateMyProfileResponse._();
  @$core.override
  UpdateMyProfileResponse createEmptyInstance() => UpdateMyProfileResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateMyProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMyProfileResponse>(
          UpdateMyProfileResponse.$_createMessage);
  static UpdateMyProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  User ensureUser() => $_ensure(0);
}

class ProposeUsernameRequest extends $pb.GeneratedMessage {
  factory ProposeUsernameRequest({
    $core.String? givenName,
    $core.String? surname,
  }) {
    final result = ProposeUsernameRequest._();
    if (givenName != null) result.givenName = givenName;
    if (surname != null) result.surname = surname;
    return result;
  }

  ProposeUsernameRequest._();

  factory ProposeUsernameRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposeUsernameRequest()..mergeFromBuffer(data, registry);
  factory ProposeUsernameRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposeUsernameRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProposeUsernameRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ProposeUsernameRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'givenName')
    ..aOS(2, _omitFieldNames ? '' : 'surname')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposeUsernameRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposeUsernameRequest copyWith(
          void Function(ProposeUsernameRequest) updates) =>
      super.copyWith((message) => updates(message as ProposeUsernameRequest))
          as ProposeUsernameRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProposeUsernameRequest() / ProposeUsernameRequest.new instead')
  static ProposeUsernameRequest create() => ProposeUsernameRequest._();
  static $pb.GeneratedMessage $_createMessage() => ProposeUsernameRequest._();
  @$core.override
  ProposeUsernameRequest createEmptyInstance() => ProposeUsernameRequest._();
  @$core.pragma('dart2js:noInline')
  static ProposeUsernameRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProposeUsernameRequest>(
          ProposeUsernameRequest.$_createMessage);
  static ProposeUsernameRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get givenName => $_getSZ(0);
  @$pb.TagNumber(1)
  set givenName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasGivenName() => $_has(0);
  @$pb.TagNumber(1)
  void clearGivenName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get surname => $_getSZ(1);
  @$pb.TagNumber(2)
  set surname($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSurname() => $_has(1);
  @$pb.TagNumber(2)
  void clearSurname() => $_clearField(2);
}

class ProposeUsernameResponse extends $pb.GeneratedMessage {
  factory ProposeUsernameResponse({
    $core.String? username,
    $core.bool? repeated,
  }) {
    final result = ProposeUsernameResponse._();
    if (username != null) result.username = username;
    if (repeated != null) result.repeated = repeated;
    return result;
  }

  ProposeUsernameResponse._();

  factory ProposeUsernameResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposeUsernameResponse()..mergeFromBuffer(data, registry);
  factory ProposeUsernameResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposeUsernameResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProposeUsernameResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ProposeUsernameResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOB(2, _omitFieldNames ? '' : 'repeated')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposeUsernameResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposeUsernameResponse copyWith(
          void Function(ProposeUsernameResponse) updates) =>
      super.copyWith((message) => updates(message as ProposeUsernameResponse))
          as ProposeUsernameResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProposeUsernameResponse() / ProposeUsernameResponse.new instead')
  static ProposeUsernameResponse create() => ProposeUsernameResponse._();
  static $pb.GeneratedMessage $_createMessage() => ProposeUsernameResponse._();
  @$core.override
  ProposeUsernameResponse createEmptyInstance() => ProposeUsernameResponse._();
  @$core.pragma('dart2js:noInline')
  static ProposeUsernameResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProposeUsernameResponse>(
          ProposeUsernameResponse.$_createMessage);
  static ProposeUsernameResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// The login made from the name was taken: username has a number or more
  /// letters of the given name.
  @$pb.TagNumber(2)
  $core.bool get repeated => $_getBF(1);
  @$pb.TagNumber(2)
  set repeated($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRepeated() => $_has(1);
  @$pb.TagNumber(2)
  void clearRepeated() => $_clearField(2);
}

/// UserService manages user accounts in the directory. Every method requires
/// a permission of the "users" module (see RoleService).
class UserServiceApi {
  final $pb.RpcClient _client;

  UserServiceApi(this._client);

  /// ListUsers returns all user accounts.
  $async.Future<ListUsersResponse> listUsers(
          $pb.ClientContext? ctx, ListUsersRequest request) =>
      _client.invoke<ListUsersResponse>(
          ctx, 'UserService', 'ListUsers', request, ListUsersResponse());

  /// GetUser returns one user account by username.
  $async.Future<GetUserResponse> getUser(
          $pb.ClientContext? ctx, GetUserRequest request) =>
      _client.invoke<GetUserResponse>(
          ctx, 'UserService', 'GetUser', request, GetUserResponse());

  /// CreateUser adds a new user account.
  $async.Future<CreateUserResponse> createUser(
          $pb.ClientContext? ctx, CreateUserRequest request) =>
      _client.invoke<CreateUserResponse>(
          ctx, 'UserService', 'CreateUser', request, CreateUserResponse());

  /// ProposeUsername makes a free login from the name by the login pattern
  /// (DirectoryService.UpdateLoginPattern); taken logins get a number. In
  /// Active Directory "free" means in the whole domain.
  $async.Future<ProposeUsernameResponse> proposeUsername(
          $pb.ClientContext? ctx, ProposeUsernameRequest request) =>
      _client.invoke<ProposeUsernameResponse>(ctx, 'UserService',
          'ProposeUsername', request, ProposeUsernameResponse());

  /// UpdateUserRoles replaces the AdminAxis roles of a user. In Active
  /// Directory: membership in the role groups of the start branch.
  $async.Future<UpdateUserRolesResponse> updateUserRoles(
          $pb.ClientContext? ctx, UpdateUserRolesRequest request) =>
      _client.invoke<UpdateUserRolesResponse>(ctx, 'UserService',
          'UpdateUserRoles', request, UpdateUserRolesResponse());

  /// UpdateUser changes the details named in update_mask.
  $async.Future<UpdateUserResponse> updateUser(
          $pb.ClientContext? ctx, UpdateUserRequest request) =>
      _client.invoke<UpdateUserResponse>(
          ctx, 'UserService', 'UpdateUser', request, UpdateUserResponse());

  /// ResetUserPassword sets a permanent password typed by the person
  /// standing next to the administrator (permanent must be true). Temporary
  /// passwords set by an administrator were replaced by links e-mailed to
  /// the person (PasswordResetService.SendPasswordResetLink, 21.12.2026).
  $async.Future<ResetUserPasswordResponse> resetUserPassword(
          $pb.ClientContext? ctx, ResetUserPasswordRequest request) =>
      _client.invoke<ResetUserPasswordResponse>(ctx, 'UserService',
          'ResetUserPassword', request, ResetUserPasswordResponse());

  /// DisableUser blocks logging in without deleting the account.
  $async.Future<DisableUserResponse> disableUser(
          $pb.ClientContext? ctx, DisableUserRequest request) =>
      _client.invoke<DisableUserResponse>(
          ctx, 'UserService', 'DisableUser', request, DisableUserResponse());

  /// EnableUser lets a disabled account log in again; in Active Directory it
  /// also unlocks an account locked after too many wrong passwords.
  $async.Future<EnableUserResponse> enableUser(
          $pb.ClientContext? ctx, EnableUserRequest request) =>
      _client.invoke<EnableUserResponse>(
          ctx, 'UserService', 'EnableUser', request, EnableUserResponse());

  /// DeleteUser removes an account. Only a disabled account can be deleted.
  $async.Future<DeleteUserResponse> deleteUser(
          $pb.ClientContext? ctx, DeleteUserRequest request) =>
      _client.invoke<DeleteUserResponse>(
          ctx, 'UserService', 'DeleteUser', request, DeleteUserResponse());

  /// ListUserContainers returns the organizational units inside the start
  /// branch where accounts can be created (Active Directory only).
  $async.Future<ListUserContainersResponse> listUserContainers(
          $pb.ClientContext? ctx, ListUserContainersRequest request) =>
      _client.invoke<ListUserContainersResponse>(ctx, 'UserService',
          'ListUserContainers', request, ListUserContainersResponse());

  /// UpdateMyProfile changes the caller's own data (self-service). Each
  /// field needs its own permission: "mobile" – self.edit_mobile. Name and
  /// job title go through change requests (later); the password through
  /// AuthService.ChangePassword.
  $async.Future<UpdateMyProfileResponse> updateMyProfile(
          $pb.ClientContext? ctx, UpdateMyProfileRequest request) =>
      _client.invoke<UpdateMyProfileResponse>(ctx, 'UserService',
          'UpdateMyProfile', request, UpdateMyProfileResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
