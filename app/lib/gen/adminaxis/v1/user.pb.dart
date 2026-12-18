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

  /// Optional details, as in User. display_name defaults to "given_name
  /// surname" when only those are set.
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

  /// UpdateUserRoles replaces the AdminAxis roles of a user.
  $async.Future<UpdateUserRolesResponse> updateUserRoles(
          $pb.ClientContext? ctx, UpdateUserRolesRequest request) =>
      _client.invoke<UpdateUserRolesResponse>(ctx, 'UserService',
          'UpdateUserRoles', request, UpdateUserRolesResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
