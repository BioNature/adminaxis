// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/change_request.proto.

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
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart'
    as $2;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

import 'change_request.pbenum.dart';
import 'user.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'change_request.pbenum.dart';

/// FieldChange is one field of a request.
class FieldChange extends $pb.GeneratedMessage {
  factory FieldChange({
    $core.String? field_1,
    $core.String? oldValue,
    $core.String? newValue,
  }) {
    final result = FieldChange._();
    if (field_1 != null) result.field_1 = field_1;
    if (oldValue != null) result.oldValue = oldValue;
    if (newValue != null) result.newValue = newValue;
    return result;
  }

  FieldChange._();

  factory FieldChange.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FieldChange()..mergeFromBuffer(data, registry);
  factory FieldChange.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FieldChange()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FieldChange',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: FieldChange.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'field')
    ..aOS(2, _omitFieldNames ? '' : 'oldValue')
    ..aOS(3, _omitFieldNames ? '' : 'newValue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FieldChange clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FieldChange copyWith(void Function(FieldChange) updates) =>
      super.copyWith((message) => updates(message as FieldChange))
          as FieldChange;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FieldChange() / FieldChange.new instead')
  static FieldChange create() => FieldChange._();
  static $pb.GeneratedMessage $_createMessage() => FieldChange._();
  @$core.override
  FieldChange createEmptyInstance() => FieldChange._();
  @$core.pragma('dart2js:noInline')
  static FieldChange getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FieldChange>(
          FieldChange.$_createMessage);
  static FieldChange? _defaultInstance;

  /// "given_name", "surname" or "title".
  @$pb.TagNumber(1)
  $core.String get field_1 => $_getSZ(0);
  @$pb.TagNumber(1)
  set field_1($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasField_1() => $_has(0);
  @$pb.TagNumber(1)
  void clearField_1() => $_clearField(1);

  /// The value when the request was made.
  @$pb.TagNumber(2)
  $core.String get oldValue => $_getSZ(1);
  @$pb.TagNumber(2)
  set oldValue($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldValue() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get newValue => $_getSZ(2);
  @$pb.TagNumber(3)
  set newValue($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewValue() => $_clearField(3);
}

class ChangeRequest extends $pb.GeneratedMessage {
  factory ChangeRequest({
    $fixnum.Int64? id,
    $core.String? username,
    $core.String? displayName,
    $core.Iterable<FieldChange>? changes,
    $core.String? comment,
    ChangeRequestState? state,
    $0.Timestamp? createTime,
    $core.String? decidedBy,
    $0.Timestamp? decideTime,
    $core.String? decisionComment,
  }) {
    final result = ChangeRequest._();
    if (id != null) result.id = id;
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (changes != null) result.changes.addAll(changes);
    if (comment != null) result.comment = comment;
    if (state != null) result.state = state;
    if (createTime != null) result.createTime = createTime;
    if (decidedBy != null) result.decidedBy = decidedBy;
    if (decideTime != null) result.decideTime = decideTime;
    if (decisionComment != null) result.decisionComment = decisionComment;
    return result;
  }

  ChangeRequest._();

  factory ChangeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangeRequest()..mergeFromBuffer(data, registry);
  factory ChangeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ChangeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ChangeRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'displayName')
    ..pPM<FieldChange>(4, _omitFieldNames ? '' : 'changes',
        subBuilder: FieldChange.$_createMessage)
    ..aOS(5, _omitFieldNames ? '' : 'comment')
    ..aE<ChangeRequestState>(6, _omitFieldNames ? '' : 'state',
        enumValues: ChangeRequestState.values)
    ..aOM<$0.Timestamp>(7, _omitFieldNames ? '' : 'createTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOS(8, _omitFieldNames ? '' : 'decidedBy')
    ..aOM<$0.Timestamp>(9, _omitFieldNames ? '' : 'decideTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOS(10, _omitFieldNames ? '' : 'decisionComment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangeRequest copyWith(void Function(ChangeRequest) updates) =>
      super.copyWith((message) => updates(message as ChangeRequest))
          as ChangeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ChangeRequest() / ChangeRequest.new instead')
  static ChangeRequest create() => ChangeRequest._();
  static $pb.GeneratedMessage $_createMessage() => ChangeRequest._();
  @$core.override
  ChangeRequest createEmptyInstance() => ChangeRequest._();
  @$core.pragma('dart2js:noInline')
  static ChangeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ChangeRequest>(
          ChangeRequest.$_createMessage);
  static ChangeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Whose data (the person who made the request).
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

  @$pb.TagNumber(4)
  $pb.PbList<FieldChange> get changes => $_getList(3);

  /// The requester's note, e.g. "nazwisko po ślubie".
  @$pb.TagNumber(5)
  $core.String get comment => $_getSZ(4);
  @$pb.TagNumber(5)
  set comment($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasComment() => $_has(4);
  @$pb.TagNumber(5)
  void clearComment() => $_clearField(5);

  @$pb.TagNumber(6)
  ChangeRequestState get state => $_getN(5);
  @$pb.TagNumber(6)
  set state(ChangeRequestState value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasState() => $_has(5);
  @$pb.TagNumber(6)
  void clearState() => $_clearField(6);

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

  /// Who approved or rejected it; empty while pending or cancelled.
  @$pb.TagNumber(8)
  $core.String get decidedBy => $_getSZ(7);
  @$pb.TagNumber(8)
  set decidedBy($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDecidedBy() => $_has(7);
  @$pb.TagNumber(8)
  void clearDecidedBy() => $_clearField(8);

  @$pb.TagNumber(9)
  $0.Timestamp get decideTime => $_getN(8);
  @$pb.TagNumber(9)
  set decideTime($0.Timestamp value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasDecideTime() => $_has(8);
  @$pb.TagNumber(9)
  void clearDecideTime() => $_clearField(9);
  @$pb.TagNumber(9)
  $0.Timestamp ensureDecideTime() => $_ensure(8);

  /// The decision's note, e.g. why it was rejected.
  @$pb.TagNumber(10)
  $core.String get decisionComment => $_getSZ(9);
  @$pb.TagNumber(10)
  set decisionComment($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasDecisionComment() => $_has(9);
  @$pb.TagNumber(10)
  void clearDecisionComment() => $_clearField(10);
}

class CreateChangeRequestRequest extends $pb.GeneratedMessage {
  factory CreateChangeRequestRequest({
    $1.User? user,
    $2.FieldMask? updateMask,
    $core.String? comment,
  }) {
    final result = CreateChangeRequestRequest._();
    if (user != null) result.user = user;
    if (updateMask != null) result.updateMask = updateMask;
    if (comment != null) result.comment = comment;
    return result;
  }

  CreateChangeRequestRequest._();

  factory CreateChangeRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChangeRequestRequest()..mergeFromBuffer(data, registry);
  factory CreateChangeRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChangeRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateChangeRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateChangeRequestRequest.$_createMessage)
    ..aOM<$1.User>(1, _omitFieldNames ? '' : 'user',
        subBuilder: $1.User.$_createMessage)
    ..aOM<$2.FieldMask>(2, _omitFieldNames ? '' : 'updateMask',
        subBuilder: $2.FieldMask.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'comment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChangeRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChangeRequestRequest copyWith(
          void Function(CreateChangeRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateChangeRequestRequest))
          as CreateChangeRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateChangeRequestRequest() / CreateChangeRequestRequest.new instead')
  static CreateChangeRequestRequest create() => CreateChangeRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateChangeRequestRequest._();
  @$core.override
  CreateChangeRequestRequest createEmptyInstance() =>
      CreateChangeRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateChangeRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateChangeRequestRequest>(
          CreateChangeRequestRequest.$_createMessage);
  static CreateChangeRequestRequest? _defaultInstance;

  /// The new values; only the fields named in update_mask are read
  /// ("given_name", "surname", "title").
  @$pb.TagNumber(1)
  $1.User get user => $_getN(0);
  @$pb.TagNumber(1)
  set user($1.User value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.User ensureUser() => $_ensure(0);

  @$pb.TagNumber(2)
  $2.FieldMask get updateMask => $_getN(1);
  @$pb.TagNumber(2)
  set updateMask($2.FieldMask value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateMask() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateMask() => $_clearField(2);
  @$pb.TagNumber(2)
  $2.FieldMask ensureUpdateMask() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get comment => $_getSZ(2);
  @$pb.TagNumber(3)
  set comment($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasComment() => $_has(2);
  @$pb.TagNumber(3)
  void clearComment() => $_clearField(3);
}

class CreateChangeRequestResponse extends $pb.GeneratedMessage {
  factory CreateChangeRequestResponse({
    ChangeRequest? changeRequest,
  }) {
    final result = CreateChangeRequestResponse._();
    if (changeRequest != null) result.changeRequest = changeRequest;
    return result;
  }

  CreateChangeRequestResponse._();

  factory CreateChangeRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChangeRequestResponse()..mergeFromBuffer(data, registry);
  factory CreateChangeRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChangeRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateChangeRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CreateChangeRequestResponse.$_createMessage)
    ..aOM<ChangeRequest>(1, _omitFieldNames ? '' : 'changeRequest',
        subBuilder: ChangeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChangeRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChangeRequestResponse copyWith(
          void Function(CreateChangeRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateChangeRequestResponse))
          as CreateChangeRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateChangeRequestResponse() / CreateChangeRequestResponse.new instead')
  static CreateChangeRequestResponse create() =>
      CreateChangeRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateChangeRequestResponse._();
  @$core.override
  CreateChangeRequestResponse createEmptyInstance() =>
      CreateChangeRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateChangeRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateChangeRequestResponse>(
          CreateChangeRequestResponse.$_createMessage);
  static CreateChangeRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ChangeRequest get changeRequest => $_getN(0);
  @$pb.TagNumber(1)
  set changeRequest(ChangeRequest value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasChangeRequest() => $_has(0);
  @$pb.TagNumber(1)
  void clearChangeRequest() => $_clearField(1);
  @$pb.TagNumber(1)
  ChangeRequest ensureChangeRequest() => $_ensure(0);
}

class ListChangeRequestsRequest extends $pb.GeneratedMessage {
  factory ListChangeRequestsRequest({
    $core.bool? mine,
    ChangeRequestState? state,
  }) {
    final result = ListChangeRequestsRequest._();
    if (mine != null) result.mine = mine;
    if (state != null) result.state = state;
    return result;
  }

  ListChangeRequestsRequest._();

  factory ListChangeRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListChangeRequestsRequest()..mergeFromBuffer(data, registry);
  factory ListChangeRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListChangeRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListChangeRequestsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListChangeRequestsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'mine')
    ..aE<ChangeRequestState>(2, _omitFieldNames ? '' : 'state',
        enumValues: ChangeRequestState.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListChangeRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListChangeRequestsRequest copyWith(
          void Function(ListChangeRequestsRequest) updates) =>
      super.copyWith((message) => updates(message as ListChangeRequestsRequest))
          as ListChangeRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListChangeRequestsRequest() / ListChangeRequestsRequest.new instead')
  static ListChangeRequestsRequest create() => ListChangeRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListChangeRequestsRequest._();
  @$core.override
  ListChangeRequestsRequest createEmptyInstance() =>
      ListChangeRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListChangeRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListChangeRequestsRequest>(
          ListChangeRequestsRequest.$_createMessage);
  static ListChangeRequestsRequest? _defaultInstance;

  /// Only the caller's own requests (also for approvers).
  @$pb.TagNumber(1)
  $core.bool get mine => $_getBF(0);
  @$pb.TagNumber(1)
  set mine($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMine() => $_has(0);
  @$pb.TagNumber(1)
  void clearMine() => $_clearField(1);

  /// Only requests in this state; unspecified: all.
  @$pb.TagNumber(2)
  ChangeRequestState get state => $_getN(1);
  @$pb.TagNumber(2)
  set state(ChangeRequestState value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);
}

class ListChangeRequestsResponse extends $pb.GeneratedMessage {
  factory ListChangeRequestsResponse({
    $core.Iterable<ChangeRequest>? changeRequests,
  }) {
    final result = ListChangeRequestsResponse._();
    if (changeRequests != null) result.changeRequests.addAll(changeRequests);
    return result;
  }

  ListChangeRequestsResponse._();

  factory ListChangeRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListChangeRequestsResponse()..mergeFromBuffer(data, registry);
  factory ListChangeRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListChangeRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListChangeRequestsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ListChangeRequestsResponse.$_createMessage)
    ..pPM<ChangeRequest>(1, _omitFieldNames ? '' : 'changeRequests',
        subBuilder: ChangeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListChangeRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListChangeRequestsResponse copyWith(
          void Function(ListChangeRequestsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListChangeRequestsResponse))
          as ListChangeRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListChangeRequestsResponse() / ListChangeRequestsResponse.new instead')
  static ListChangeRequestsResponse create() => ListChangeRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListChangeRequestsResponse._();
  @$core.override
  ListChangeRequestsResponse createEmptyInstance() =>
      ListChangeRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListChangeRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListChangeRequestsResponse>(
          ListChangeRequestsResponse.$_createMessage);
  static ListChangeRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ChangeRequest> get changeRequests => $_getList(0);
}

class ApproveChangeRequestRequest extends $pb.GeneratedMessage {
  factory ApproveChangeRequestRequest({
    $fixnum.Int64? id,
    $core.String? comment,
  }) {
    final result = ApproveChangeRequestRequest._();
    if (id != null) result.id = id;
    if (comment != null) result.comment = comment;
    return result;
  }

  ApproveChangeRequestRequest._();

  factory ApproveChangeRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApproveChangeRequestRequest()..mergeFromBuffer(data, registry);
  factory ApproveChangeRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApproveChangeRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApproveChangeRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ApproveChangeRequestRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'comment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApproveChangeRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApproveChangeRequestRequest copyWith(
          void Function(ApproveChangeRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ApproveChangeRequestRequest))
          as ApproveChangeRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApproveChangeRequestRequest() / ApproveChangeRequestRequest.new instead')
  static ApproveChangeRequestRequest create() =>
      ApproveChangeRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ApproveChangeRequestRequest._();
  @$core.override
  ApproveChangeRequestRequest createEmptyInstance() =>
      ApproveChangeRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static ApproveChangeRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApproveChangeRequestRequest>(
          ApproveChangeRequestRequest.$_createMessage);
  static ApproveChangeRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get comment => $_getSZ(1);
  @$pb.TagNumber(2)
  set comment($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasComment() => $_has(1);
  @$pb.TagNumber(2)
  void clearComment() => $_clearField(2);
}

class ApproveChangeRequestResponse extends $pb.GeneratedMessage {
  factory ApproveChangeRequestResponse({
    ChangeRequest? changeRequest,
  }) {
    final result = ApproveChangeRequestResponse._();
    if (changeRequest != null) result.changeRequest = changeRequest;
    return result;
  }

  ApproveChangeRequestResponse._();

  factory ApproveChangeRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApproveChangeRequestResponse()..mergeFromBuffer(data, registry);
  factory ApproveChangeRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApproveChangeRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApproveChangeRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ApproveChangeRequestResponse.$_createMessage)
    ..aOM<ChangeRequest>(1, _omitFieldNames ? '' : 'changeRequest',
        subBuilder: ChangeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApproveChangeRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApproveChangeRequestResponse copyWith(
          void Function(ApproveChangeRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ApproveChangeRequestResponse))
          as ApproveChangeRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApproveChangeRequestResponse() / ApproveChangeRequestResponse.new instead')
  static ApproveChangeRequestResponse create() =>
      ApproveChangeRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ApproveChangeRequestResponse._();
  @$core.override
  ApproveChangeRequestResponse createEmptyInstance() =>
      ApproveChangeRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static ApproveChangeRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApproveChangeRequestResponse>(
          ApproveChangeRequestResponse.$_createMessage);
  static ApproveChangeRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ChangeRequest get changeRequest => $_getN(0);
  @$pb.TagNumber(1)
  set changeRequest(ChangeRequest value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasChangeRequest() => $_has(0);
  @$pb.TagNumber(1)
  void clearChangeRequest() => $_clearField(1);
  @$pb.TagNumber(1)
  ChangeRequest ensureChangeRequest() => $_ensure(0);
}

class RejectChangeRequestRequest extends $pb.GeneratedMessage {
  factory RejectChangeRequestRequest({
    $fixnum.Int64? id,
    $core.String? comment,
  }) {
    final result = RejectChangeRequestRequest._();
    if (id != null) result.id = id;
    if (comment != null) result.comment = comment;
    return result;
  }

  RejectChangeRequestRequest._();

  factory RejectChangeRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RejectChangeRequestRequest()..mergeFromBuffer(data, registry);
  factory RejectChangeRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RejectChangeRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RejectChangeRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: RejectChangeRequestRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'comment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RejectChangeRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RejectChangeRequestRequest copyWith(
          void Function(RejectChangeRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RejectChangeRequestRequest))
          as RejectChangeRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RejectChangeRequestRequest() / RejectChangeRequestRequest.new instead')
  static RejectChangeRequestRequest create() => RejectChangeRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RejectChangeRequestRequest._();
  @$core.override
  RejectChangeRequestRequest createEmptyInstance() =>
      RejectChangeRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static RejectChangeRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RejectChangeRequestRequest>(
          RejectChangeRequestRequest.$_createMessage);
  static RejectChangeRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Why; shown to the requester.
  @$pb.TagNumber(2)
  $core.String get comment => $_getSZ(1);
  @$pb.TagNumber(2)
  set comment($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasComment() => $_has(1);
  @$pb.TagNumber(2)
  void clearComment() => $_clearField(2);
}

class RejectChangeRequestResponse extends $pb.GeneratedMessage {
  factory RejectChangeRequestResponse({
    ChangeRequest? changeRequest,
  }) {
    final result = RejectChangeRequestResponse._();
    if (changeRequest != null) result.changeRequest = changeRequest;
    return result;
  }

  RejectChangeRequestResponse._();

  factory RejectChangeRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RejectChangeRequestResponse()..mergeFromBuffer(data, registry);
  factory RejectChangeRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RejectChangeRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RejectChangeRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: RejectChangeRequestResponse.$_createMessage)
    ..aOM<ChangeRequest>(1, _omitFieldNames ? '' : 'changeRequest',
        subBuilder: ChangeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RejectChangeRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RejectChangeRequestResponse copyWith(
          void Function(RejectChangeRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RejectChangeRequestResponse))
          as RejectChangeRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RejectChangeRequestResponse() / RejectChangeRequestResponse.new instead')
  static RejectChangeRequestResponse create() =>
      RejectChangeRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RejectChangeRequestResponse._();
  @$core.override
  RejectChangeRequestResponse createEmptyInstance() =>
      RejectChangeRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static RejectChangeRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RejectChangeRequestResponse>(
          RejectChangeRequestResponse.$_createMessage);
  static RejectChangeRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ChangeRequest get changeRequest => $_getN(0);
  @$pb.TagNumber(1)
  set changeRequest(ChangeRequest value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasChangeRequest() => $_has(0);
  @$pb.TagNumber(1)
  void clearChangeRequest() => $_clearField(1);
  @$pb.TagNumber(1)
  ChangeRequest ensureChangeRequest() => $_ensure(0);
}

class CancelChangeRequestRequest extends $pb.GeneratedMessage {
  factory CancelChangeRequestRequest({
    $fixnum.Int64? id,
  }) {
    final result = CancelChangeRequestRequest._();
    if (id != null) result.id = id;
    return result;
  }

  CancelChangeRequestRequest._();

  factory CancelChangeRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelChangeRequestRequest()..mergeFromBuffer(data, registry);
  factory CancelChangeRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelChangeRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelChangeRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelChangeRequestRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelChangeRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelChangeRequestRequest copyWith(
          void Function(CancelChangeRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CancelChangeRequestRequest))
          as CancelChangeRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelChangeRequestRequest() / CancelChangeRequestRequest.new instead')
  static CancelChangeRequestRequest create() => CancelChangeRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelChangeRequestRequest._();
  @$core.override
  CancelChangeRequestRequest createEmptyInstance() =>
      CancelChangeRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelChangeRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelChangeRequestRequest>(
          CancelChangeRequestRequest.$_createMessage);
  static CancelChangeRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class CancelChangeRequestResponse extends $pb.GeneratedMessage {
  factory CancelChangeRequestResponse({
    ChangeRequest? changeRequest,
  }) {
    final result = CancelChangeRequestResponse._();
    if (changeRequest != null) result.changeRequest = changeRequest;
    return result;
  }

  CancelChangeRequestResponse._();

  factory CancelChangeRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelChangeRequestResponse()..mergeFromBuffer(data, registry);
  factory CancelChangeRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelChangeRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelChangeRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelChangeRequestResponse.$_createMessage)
    ..aOM<ChangeRequest>(1, _omitFieldNames ? '' : 'changeRequest',
        subBuilder: ChangeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelChangeRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelChangeRequestResponse copyWith(
          void Function(CancelChangeRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelChangeRequestResponse))
          as CancelChangeRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelChangeRequestResponse() / CancelChangeRequestResponse.new instead')
  static CancelChangeRequestResponse create() =>
      CancelChangeRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelChangeRequestResponse._();
  @$core.override
  CancelChangeRequestResponse createEmptyInstance() =>
      CancelChangeRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelChangeRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelChangeRequestResponse>(
          CancelChangeRequestResponse.$_createMessage);
  static CancelChangeRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ChangeRequest get changeRequest => $_getN(0);
  @$pb.TagNumber(1)
  set changeRequest(ChangeRequest value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasChangeRequest() => $_has(0);
  @$pb.TagNumber(1)
  void clearChangeRequest() => $_clearField(1);
  @$pb.TagNumber(1)
  ChangeRequest ensureChangeRequest() => $_ensure(0);
}

/// ChangeRequestService handles requests to change one's own data that need
/// approval (docs/architektura/plan-backendu.md, section 7, "Zarządzanie
/// kontami i samoobsługa"): given name, surname and job title. A person has
/// at most one pending request. Someone with users.approve_changes approves
/// it (the change is then written to the directory) or rejects it; nobody
/// decides on their own request.
class ChangeRequestServiceApi {
  final $pb.RpcClient _client;

  ChangeRequestServiceApi(this._client);

  /// CreateChangeRequest submits a request for the caller's own account
  /// (permission self.request_changes).
  $async.Future<CreateChangeRequestResponse> createChangeRequest(
          $pb.ClientContext? ctx, CreateChangeRequestRequest request) =>
      _client.invoke<CreateChangeRequestResponse>(ctx, 'ChangeRequestService',
          'CreateChangeRequest', request, CreateChangeRequestResponse());

  /// ListChangeRequests returns requests, newest first: all of them for
  /// someone with users.approve_changes, otherwise only the caller's own.
  $async.Future<ListChangeRequestsResponse> listChangeRequests(
          $pb.ClientContext? ctx, ListChangeRequestsRequest request) =>
      _client.invoke<ListChangeRequestsResponse>(ctx, 'ChangeRequestService',
          'ListChangeRequests', request, ListChangeRequestsResponse());

  /// ApproveChangeRequest writes the change to the directory
  /// (users.approve_changes).
  $async.Future<ApproveChangeRequestResponse> approveChangeRequest(
          $pb.ClientContext? ctx, ApproveChangeRequestRequest request) =>
      _client.invoke<ApproveChangeRequestResponse>(ctx, 'ChangeRequestService',
          'ApproveChangeRequest', request, ApproveChangeRequestResponse());

  /// RejectChangeRequest closes the request without a change
  /// (users.approve_changes).
  $async.Future<RejectChangeRequestResponse> rejectChangeRequest(
          $pb.ClientContext? ctx, RejectChangeRequestRequest request) =>
      _client.invoke<RejectChangeRequestResponse>(ctx, 'ChangeRequestService',
          'RejectChangeRequest', request, RejectChangeRequestResponse());

  /// CancelChangeRequest withdraws the caller's own pending request.
  $async.Future<CancelChangeRequestResponse> cancelChangeRequest(
          $pb.ClientContext? ctx, CancelChangeRequestRequest request) =>
      _client.invoke<CancelChangeRequestResponse>(ctx, 'ChangeRequestService',
          'CancelChangeRequest', request, CancelChangeRequestResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
