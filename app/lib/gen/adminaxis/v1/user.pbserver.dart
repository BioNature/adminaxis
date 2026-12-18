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

import 'user.pb.dart' as $2;
import 'user.pbjson.dart';

export 'user.pb.dart';

abstract class UserServiceBase extends $pb.GeneratedService {
  $async.Future<$2.ListUsersResponse> listUsers(
      $pb.ServerContext ctx, $2.ListUsersRequest request);
  $async.Future<$2.GetUserResponse> getUser(
      $pb.ServerContext ctx, $2.GetUserRequest request);
  $async.Future<$2.CreateUserResponse> createUser(
      $pb.ServerContext ctx, $2.CreateUserRequest request);
  $async.Future<$2.UpdateUserRolesResponse> updateUserRoles(
      $pb.ServerContext ctx, $2.UpdateUserRolesRequest request);
  $async.Future<$2.UpdateUserResponse> updateUser(
      $pb.ServerContext ctx, $2.UpdateUserRequest request);
  $async.Future<$2.ResetUserPasswordResponse> resetUserPassword(
      $pb.ServerContext ctx, $2.ResetUserPasswordRequest request);
  $async.Future<$2.DisableUserResponse> disableUser(
      $pb.ServerContext ctx, $2.DisableUserRequest request);
  $async.Future<$2.EnableUserResponse> enableUser(
      $pb.ServerContext ctx, $2.EnableUserRequest request);
  $async.Future<$2.DeleteUserResponse> deleteUser(
      $pb.ServerContext ctx, $2.DeleteUserRequest request);
  $async.Future<$2.ListUserContainersResponse> listUserContainers(
      $pb.ServerContext ctx, $2.ListUserContainersRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListUsers':
        return $2.ListUsersRequest();
      case 'GetUser':
        return $2.GetUserRequest();
      case 'CreateUser':
        return $2.CreateUserRequest();
      case 'UpdateUserRoles':
        return $2.UpdateUserRolesRequest();
      case 'UpdateUser':
        return $2.UpdateUserRequest();
      case 'ResetUserPassword':
        return $2.ResetUserPasswordRequest();
      case 'DisableUser':
        return $2.DisableUserRequest();
      case 'EnableUser':
        return $2.EnableUserRequest();
      case 'DeleteUser':
        return $2.DeleteUserRequest();
      case 'ListUserContainers':
        return $2.ListUserContainersRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListUsers':
        return listUsers(ctx, request as $2.ListUsersRequest);
      case 'GetUser':
        return getUser(ctx, request as $2.GetUserRequest);
      case 'CreateUser':
        return createUser(ctx, request as $2.CreateUserRequest);
      case 'UpdateUserRoles':
        return updateUserRoles(ctx, request as $2.UpdateUserRolesRequest);
      case 'UpdateUser':
        return updateUser(ctx, request as $2.UpdateUserRequest);
      case 'ResetUserPassword':
        return resetUserPassword(ctx, request as $2.ResetUserPasswordRequest);
      case 'DisableUser':
        return disableUser(ctx, request as $2.DisableUserRequest);
      case 'EnableUser':
        return enableUser(ctx, request as $2.EnableUserRequest);
      case 'DeleteUser':
        return deleteUser(ctx, request as $2.DeleteUserRequest);
      case 'ListUserContainers':
        return listUserContainers(ctx, request as $2.ListUserContainersRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => UserServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => UserServiceBase$messageJson;
}
