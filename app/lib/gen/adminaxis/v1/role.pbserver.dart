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

import 'role.pb.dart' as $2;
import 'role.pbjson.dart';

export 'role.pb.dart';

abstract class RoleServiceBase extends $pb.GeneratedService {
  $async.Future<$2.ListPermissionsResponse> listPermissions(
      $pb.ServerContext ctx, $2.ListPermissionsRequest request);
  $async.Future<$2.ListRolesResponse> listRoles(
      $pb.ServerContext ctx, $2.ListRolesRequest request);
  $async.Future<$2.GetRoleResponse> getRole(
      $pb.ServerContext ctx, $2.GetRoleRequest request);
  $async.Future<$2.CreateRoleResponse> createRole(
      $pb.ServerContext ctx, $2.CreateRoleRequest request);
  $async.Future<$2.UpdateRoleResponse> updateRole(
      $pb.ServerContext ctx, $2.UpdateRoleRequest request);
  $async.Future<$2.DeleteRoleResponse> deleteRole(
      $pb.ServerContext ctx, $2.DeleteRoleRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListPermissions':
        return $2.ListPermissionsRequest();
      case 'ListRoles':
        return $2.ListRolesRequest();
      case 'GetRole':
        return $2.GetRoleRequest();
      case 'CreateRole':
        return $2.CreateRoleRequest();
      case 'UpdateRole':
        return $2.UpdateRoleRequest();
      case 'DeleteRole':
        return $2.DeleteRoleRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListPermissions':
        return listPermissions(ctx, request as $2.ListPermissionsRequest);
      case 'ListRoles':
        return listRoles(ctx, request as $2.ListRolesRequest);
      case 'GetRole':
        return getRole(ctx, request as $2.GetRoleRequest);
      case 'CreateRole':
        return createRole(ctx, request as $2.CreateRoleRequest);
      case 'UpdateRole':
        return updateRole(ctx, request as $2.UpdateRoleRequest);
      case 'DeleteRole':
        return deleteRole(ctx, request as $2.DeleteRoleRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => RoleServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => RoleServiceBase$messageJson;
}
