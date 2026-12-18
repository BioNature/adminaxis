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

import 'user.pb.dart' as $3;
import 'user.pbjson.dart';

export 'user.pb.dart';

abstract class UserServiceBase extends $pb.GeneratedService {
  $async.Future<$3.ListUsersResponse> listUsers(
      $pb.ServerContext ctx, $3.ListUsersRequest request);
  $async.Future<$3.GetUserResponse> getUser(
      $pb.ServerContext ctx, $3.GetUserRequest request);
  $async.Future<$3.CreateUserResponse> createUser(
      $pb.ServerContext ctx, $3.CreateUserRequest request);
  $async.Future<$3.ProposeUsernameResponse> proposeUsername(
      $pb.ServerContext ctx, $3.ProposeUsernameRequest request);
  $async.Future<$3.UpdateUserRolesResponse> updateUserRoles(
      $pb.ServerContext ctx, $3.UpdateUserRolesRequest request);
  $async.Future<$3.UpdateUserResponse> updateUser(
      $pb.ServerContext ctx, $3.UpdateUserRequest request);
  $async.Future<$3.ResetUserPasswordResponse> resetUserPassword(
      $pb.ServerContext ctx, $3.ResetUserPasswordRequest request);
  $async.Future<$3.DisableUserResponse> disableUser(
      $pb.ServerContext ctx, $3.DisableUserRequest request);
  $async.Future<$3.EnableUserResponse> enableUser(
      $pb.ServerContext ctx, $3.EnableUserRequest request);
  $async.Future<$3.DeleteUserResponse> deleteUser(
      $pb.ServerContext ctx, $3.DeleteUserRequest request);
  $async.Future<$3.ListUserContainersResponse> listUserContainers(
      $pb.ServerContext ctx, $3.ListUserContainersRequest request);
  $async.Future<$3.UpdateMyProfileResponse> updateMyProfile(
      $pb.ServerContext ctx, $3.UpdateMyProfileRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListUsers':
        return $3.ListUsersRequest();
      case 'GetUser':
        return $3.GetUserRequest();
      case 'CreateUser':
        return $3.CreateUserRequest();
      case 'ProposeUsername':
        return $3.ProposeUsernameRequest();
      case 'UpdateUserRoles':
        return $3.UpdateUserRolesRequest();
      case 'UpdateUser':
        return $3.UpdateUserRequest();
      case 'ResetUserPassword':
        return $3.ResetUserPasswordRequest();
      case 'DisableUser':
        return $3.DisableUserRequest();
      case 'EnableUser':
        return $3.EnableUserRequest();
      case 'DeleteUser':
        return $3.DeleteUserRequest();
      case 'ListUserContainers':
        return $3.ListUserContainersRequest();
      case 'UpdateMyProfile':
        return $3.UpdateMyProfileRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListUsers':
        return listUsers(ctx, request as $3.ListUsersRequest);
      case 'GetUser':
        return getUser(ctx, request as $3.GetUserRequest);
      case 'CreateUser':
        return createUser(ctx, request as $3.CreateUserRequest);
      case 'ProposeUsername':
        return proposeUsername(ctx, request as $3.ProposeUsernameRequest);
      case 'UpdateUserRoles':
        return updateUserRoles(ctx, request as $3.UpdateUserRolesRequest);
      case 'UpdateUser':
        return updateUser(ctx, request as $3.UpdateUserRequest);
      case 'ResetUserPassword':
        return resetUserPassword(ctx, request as $3.ResetUserPasswordRequest);
      case 'DisableUser':
        return disableUser(ctx, request as $3.DisableUserRequest);
      case 'EnableUser':
        return enableUser(ctx, request as $3.EnableUserRequest);
      case 'DeleteUser':
        return deleteUser(ctx, request as $3.DeleteUserRequest);
      case 'ListUserContainers':
        return listUserContainers(ctx, request as $3.ListUserContainersRequest);
      case 'UpdateMyProfile':
        return updateMyProfile(ctx, request as $3.UpdateMyProfileRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => UserServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => UserServiceBase$messageJson;
}
