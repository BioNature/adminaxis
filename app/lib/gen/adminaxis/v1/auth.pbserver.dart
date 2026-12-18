// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/auth.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'auth.pb.dart' as $2;
import 'auth.pbjson.dart';
import 'user.pb.dart' as $1;

export 'auth.pb.dart';

abstract class AuthServiceBase extends $pb.GeneratedService {
  $async.Future<$2.LoginResponse> login(
      $pb.ServerContext ctx, $2.LoginRequest request);
  $async.Future<$2.LogoutResponse> logout(
      $pb.ServerContext ctx, $2.LogoutRequest request);
  $async.Future<$2.WhoAmIResponse> whoAmI(
      $pb.ServerContext ctx, $2.WhoAmIRequest request);
  $async.Future<$2.ChangePasswordResponse> changePassword(
      $pb.ServerContext ctx, $2.ChangePasswordRequest request);
  $async.Future<$1.GetPasswordPolicyResponse> getPasswordPolicy(
      $pb.ServerContext ctx, $1.GetPasswordPolicyRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'Login':
        return $2.LoginRequest();
      case 'Logout':
        return $2.LogoutRequest();
      case 'WhoAmI':
        return $2.WhoAmIRequest();
      case 'ChangePassword':
        return $2.ChangePasswordRequest();
      case 'GetPasswordPolicy':
        return $1.GetPasswordPolicyRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'Login':
        return login(ctx, request as $2.LoginRequest);
      case 'Logout':
        return logout(ctx, request as $2.LogoutRequest);
      case 'WhoAmI':
        return whoAmI(ctx, request as $2.WhoAmIRequest);
      case 'ChangePassword':
        return changePassword(ctx, request as $2.ChangePasswordRequest);
      case 'GetPasswordPolicy':
        return getPasswordPolicy(ctx, request as $1.GetPasswordPolicyRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => AuthServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => AuthServiceBase$messageJson;
}
