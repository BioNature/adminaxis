// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/system.proto.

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

import 'system.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'system.pbenum.dart';

class GetServiceStatusRequest extends $pb.GeneratedMessage {
  factory GetServiceStatusRequest({
    Service? service,
  }) {
    final result = GetServiceStatusRequest._();
    if (service != null) result.service = service;
    return result;
  }

  GetServiceStatusRequest._();

  factory GetServiceStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceStatusRequest()..mergeFromBuffer(data, registry);
  factory GetServiceStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetServiceStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetServiceStatusRequest.$_createMessage)
    ..aE<Service>(1, _omitFieldNames ? '' : 'service',
        enumValues: Service.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceStatusRequest copyWith(
          void Function(GetServiceStatusRequest) updates) =>
      super.copyWith((message) => updates(message as GetServiceStatusRequest))
          as GetServiceStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetServiceStatusRequest() / GetServiceStatusRequest.new instead')
  static GetServiceStatusRequest create() => GetServiceStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetServiceStatusRequest._();
  @$core.override
  GetServiceStatusRequest createEmptyInstance() => GetServiceStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetServiceStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetServiceStatusRequest>(
          GetServiceStatusRequest.$_createMessage);
  static GetServiceStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Service get service => $_getN(0);
  @$pb.TagNumber(1)
  set service(Service value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasService() => $_has(0);
  @$pb.TagNumber(1)
  void clearService() => $_clearField(1);
}

class GetServiceStatusResponse extends $pb.GeneratedMessage {
  factory GetServiceStatusResponse({
    ServiceStatus? status,
  }) {
    final result = GetServiceStatusResponse._();
    if (status != null) result.status = status;
    return result;
  }

  GetServiceStatusResponse._();

  factory GetServiceStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceStatusResponse()..mergeFromBuffer(data, registry);
  factory GetServiceStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetServiceStatusResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetServiceStatusResponse.$_createMessage)
    ..aOM<ServiceStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: ServiceStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceStatusResponse copyWith(
          void Function(GetServiceStatusResponse) updates) =>
      super.copyWith((message) => updates(message as GetServiceStatusResponse))
          as GetServiceStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetServiceStatusResponse() / GetServiceStatusResponse.new instead')
  static GetServiceStatusResponse create() => GetServiceStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetServiceStatusResponse._();
  @$core.override
  GetServiceStatusResponse createEmptyInstance() =>
      GetServiceStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static GetServiceStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetServiceStatusResponse>(
          GetServiceStatusResponse.$_createMessage);
  static GetServiceStatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ServiceStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(ServiceStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  ServiceStatus ensureStatus() => $_ensure(0);
}

/// ServiceStatus describes a service and the result of checking it.
class ServiceStatus extends $pb.GeneratedMessage {
  factory ServiceStatus({
    Service? service,
    $core.bool? deployed,
    $core.String? name,
    $core.String? user,
    $core.String? address,
    $core.String? serverName,
    $core.String? image,
    $core.String? kubernetes,
    $core.Iterable<ServiceCheck>? checks,
    $core.String? error,
  }) {
    final result = ServiceStatus._();
    if (service != null) result.service = service;
    if (deployed != null) result.deployed = deployed;
    if (name != null) result.name = name;
    if (user != null) result.user = user;
    if (address != null) result.address = address;
    if (serverName != null) result.serverName = serverName;
    if (image != null) result.image = image;
    if (kubernetes != null) result.kubernetes = kubernetes;
    if (checks != null) result.checks.addAll(checks);
    if (error != null) result.error = error;
    return result;
  }

  ServiceStatus._();

  factory ServiceStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceStatus()..mergeFromBuffer(data, registry);
  factory ServiceStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServiceStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ServiceStatus.$_createMessage)
    ..aE<Service>(1, _omitFieldNames ? '' : 'service',
        enumValues: Service.values)
    ..aOB(2, _omitFieldNames ? '' : 'deployed')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'user')
    ..aOS(5, _omitFieldNames ? '' : 'address')
    ..aOS(6, _omitFieldNames ? '' : 'serverName')
    ..aOS(7, _omitFieldNames ? '' : 'image')
    ..aOS(8, _omitFieldNames ? '' : 'kubernetes')
    ..pPM<ServiceCheck>(9, _omitFieldNames ? '' : 'checks',
        subBuilder: ServiceCheck.$_createMessage)
    ..aOS(10, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceStatus copyWith(void Function(ServiceStatus) updates) =>
      super.copyWith((message) => updates(message as ServiceStatus))
          as ServiceStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServiceStatus() / ServiceStatus.new instead')
  static ServiceStatus create() => ServiceStatus._();
  static $pb.GeneratedMessage $_createMessage() => ServiceStatus._();
  @$core.override
  ServiceStatus createEmptyInstance() => ServiceStatus._();
  @$core.pragma('dart2js:noInline')
  static ServiceStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServiceStatus>(
          ServiceStatus.$_createMessage);
  static ServiceStatus? _defaultInstance;

  @$pb.TagNumber(1)
  Service get service => $_getN(0);
  @$pb.TagNumber(1)
  set service(Service value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasService() => $_has(0);
  @$pb.TagNumber(1)
  void clearService() => $_clearField(1);

  /// False when the service is not set up on this server (then only error
  /// is set).
  @$pb.TagNumber(2)
  $core.bool get deployed => $_getBF(1);
  @$pb.TagNumber(2)
  set deployed($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeployed() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeployed() => $_clearField(2);

  /// Directory suffix (e.g. "dc=adminaxis,dc=internal") or database name.
  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  /// Account the Control Plane connects as.
  @$pb.TagNumber(4)
  $core.String get user => $_getSZ(3);
  @$pb.TagNumber(4)
  set user($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUser() => $_has(3);
  @$pb.TagNumber(4)
  void clearUser() => $_clearField(4);

  /// host:port inside k3s and the name in the service's certificate.
  @$pb.TagNumber(5)
  $core.String get address => $_getSZ(4);
  @$pb.TagNumber(5)
  set address($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAddress() => $_has(4);
  @$pb.TagNumber(5)
  void clearAddress() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get serverName => $_getSZ(5);
  @$pb.TagNumber(6)
  set serverName($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasServerName() => $_has(5);
  @$pb.TagNumber(6)
  void clearServerName() => $_clearField(6);

  /// Container image, e.g. "localhost/adminaxis-openldap:v0.7.0".
  @$pb.TagNumber(7)
  $core.String get image => $_getSZ(6);
  @$pb.TagNumber(7)
  set image($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasImage() => $_has(6);
  @$pb.TagNumber(7)
  void clearImage() => $_clearField(7);

  /// The Kubernetes view of the service (pods and volumes), as text.
  @$pb.TagNumber(8)
  $core.String get kubernetes => $_getSZ(7);
  @$pb.TagNumber(8)
  set kubernetes($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasKubernetes() => $_has(7);
  @$pb.TagNumber(8)
  void clearKubernetes() => $_clearField(8);

  /// The checks, in order.
  @$pb.TagNumber(9)
  $pb.PbList<ServiceCheck> get checks => $_getList(8);

  /// Set when the status could not be read at all.
  @$pb.TagNumber(10)
  $core.String get error => $_getSZ(9);
  @$pb.TagNumber(10)
  set error($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasError() => $_has(9);
  @$pb.TagNumber(10)
  void clearError() => $_clearField(10);
}

/// ServiceCheck is one check of a service.
class ServiceCheck extends $pb.GeneratedMessage {
  factory ServiceCheck({
    $core.String? id,
    $core.bool? ok,
    $core.String? error,
    $fixnum.Int64? count,
    $core.String? detail,
  }) {
    final result = ServiceCheck._();
    if (id != null) result.id = id;
    if (ok != null) result.ok = ok;
    if (error != null) result.error = error;
    if (count != null) result.count = count;
    if (detail != null) result.detail = detail;
    return result;
  }

  ServiceCheck._();

  factory ServiceCheck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceCheck()..mergeFromBuffer(data, registry);
  factory ServiceCheck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServiceCheck()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServiceCheck',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ServiceCheck.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'ok')
    ..aOS(3, _omitFieldNames ? '' : 'error')
    ..aInt64(4, _omitFieldNames ? '' : 'count')
    ..aOS(5, _omitFieldNames ? '' : 'detail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceCheck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServiceCheck copyWith(void Function(ServiceCheck) updates) =>
      super.copyWith((message) => updates(message as ServiceCheck))
          as ServiceCheck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServiceCheck() / ServiceCheck.new instead')
  static ServiceCheck create() => ServiceCheck._();
  static $pb.GeneratedMessage $_createMessage() => ServiceCheck._();
  @$core.override
  ServiceCheck createEmptyInstance() => ServiceCheck._();
  @$core.pragma('dart2js:noInline')
  static ServiceCheck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServiceCheck>(
          ServiceCheck.$_createMessage);
  static ServiceCheck? _defaultInstance;

  /// What was checked: "connection", "users", "account_zero" (directory);
  /// "connection", "schema", "sessions" (database).
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get ok => $_getBF(1);
  @$pb.TagNumber(2)
  set ok($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOk() => $_has(1);
  @$pb.TagNumber(2)
  void clearOk() => $_clearField(2);

  /// Why the check failed.
  @$pb.TagNumber(3)
  $core.String get error => $_getSZ(2);
  @$pb.TagNumber(3)
  set error($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasError() => $_has(2);
  @$pb.TagNumber(3)
  void clearError() => $_clearField(3);

  /// A number the check found: accounts, schema version, active sessions.
  @$pb.TagNumber(4)
  $fixnum.Int64 get count => $_getI64(3);
  @$pb.TagNumber(4)
  set count($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearCount() => $_clearField(4);

  /// Extra detail, e.g. account 0's login.
  @$pb.TagNumber(5)
  $core.String get detail => $_getSZ(4);
  @$pb.TagNumber(5)
  set detail($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDetail() => $_has(4);
  @$pb.TagNumber(5)
  void clearDetail() => $_clearField(5);
}

class GetServiceLogsRequest extends $pb.GeneratedMessage {
  factory GetServiceLogsRequest({
    Service? service,
    $core.int? tail,
  }) {
    final result = GetServiceLogsRequest._();
    if (service != null) result.service = service;
    if (tail != null) result.tail = tail;
    return result;
  }

  GetServiceLogsRequest._();

  factory GetServiceLogsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceLogsRequest()..mergeFromBuffer(data, registry);
  factory GetServiceLogsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceLogsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetServiceLogsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetServiceLogsRequest.$_createMessage)
    ..aE<Service>(1, _omitFieldNames ? '' : 'service',
        enumValues: Service.values)
    ..aI(2, _omitFieldNames ? '' : 'tail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceLogsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceLogsRequest copyWith(
          void Function(GetServiceLogsRequest) updates) =>
      super.copyWith((message) => updates(message as GetServiceLogsRequest))
          as GetServiceLogsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetServiceLogsRequest() / GetServiceLogsRequest.new instead')
  static GetServiceLogsRequest create() => GetServiceLogsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetServiceLogsRequest._();
  @$core.override
  GetServiceLogsRequest createEmptyInstance() => GetServiceLogsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetServiceLogsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetServiceLogsRequest>(
          GetServiceLogsRequest.$_createMessage);
  static GetServiceLogsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  Service get service => $_getN(0);
  @$pb.TagNumber(1)
  set service(Service value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasService() => $_has(0);
  @$pb.TagNumber(1)
  void clearService() => $_clearField(1);

  /// Number of last lines; default 100, at most 2000.
  @$pb.TagNumber(2)
  $core.int get tail => $_getIZ(1);
  @$pb.TagNumber(2)
  set tail($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTail() => $_has(1);
  @$pb.TagNumber(2)
  void clearTail() => $_clearField(2);
}

class GetServiceLogsResponse extends $pb.GeneratedMessage {
  factory GetServiceLogsResponse({
    $core.Iterable<$core.String>? lines,
  }) {
    final result = GetServiceLogsResponse._();
    if (lines != null) result.lines.addAll(lines);
    return result;
  }

  GetServiceLogsResponse._();

  factory GetServiceLogsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceLogsResponse()..mergeFromBuffer(data, registry);
  factory GetServiceLogsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetServiceLogsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetServiceLogsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetServiceLogsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'lines')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceLogsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetServiceLogsResponse copyWith(
          void Function(GetServiceLogsResponse) updates) =>
      super.copyWith((message) => updates(message as GetServiceLogsResponse))
          as GetServiceLogsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetServiceLogsResponse() / GetServiceLogsResponse.new instead')
  static GetServiceLogsResponse create() => GetServiceLogsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetServiceLogsResponse._();
  @$core.override
  GetServiceLogsResponse createEmptyInstance() => GetServiceLogsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetServiceLogsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetServiceLogsResponse>(
          GetServiceLogsResponse.$_createMessage);
  static GetServiceLogsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get lines => $_getList(0);
}

/// SystemService shows the state of the services AdminAxis runs in k3s (the
/// internal OpenLDAP and the database), for logged-in people with the
/// system.view permission. Repairs are not here: they stay on the server
/// ("sudo adminaxis ldap repair"), where they work even when the API does
/// not.
class SystemServiceApi {
  final $pb.RpcClient _client;

  SystemServiceApi(this._client);

  /// GetServiceStatus checks a service: where it runs and whether it works.
  $async.Future<GetServiceStatusResponse> getServiceStatus(
          $pb.ClientContext? ctx, GetServiceStatusRequest request) =>
      _client.invoke<GetServiceStatusResponse>(ctx, 'SystemService',
          'GetServiceStatus', request, GetServiceStatusResponse());

  /// GetServiceLogs returns the last lines of a service's log.
  $async.Future<GetServiceLogsResponse> getServiceLogs(
          $pb.ClientContext? ctx, GetServiceLogsRequest request) =>
      _client.invoke<GetServiceLogsResponse>(ctx, 'SystemService',
          'GetServiceLogs', request, GetServiceLogsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
