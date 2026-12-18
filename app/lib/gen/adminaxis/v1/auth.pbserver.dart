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

import 'auth.pb.dart' as $3;
import 'auth.pbjson.dart';
import 'user.pb.dart' as $1;

export 'auth.pb.dart';

abstract class AuthServiceBase extends $pb.GeneratedService {
  $async.Future<$3.LoginResponse> login(
      $pb.ServerContext ctx, $3.LoginRequest request);
  $async.Future<$3.LogoutResponse> logout(
      $pb.ServerContext ctx, $3.LogoutRequest request);
  $async.Future<$3.WhoAmIResponse> whoAmI(
      $pb.ServerContext ctx, $3.WhoAmIRequest request);
  $async.Future<$3.ChangePasswordResponse> changePassword(
      $pb.ServerContext ctx, $3.ChangePasswordRequest request);
  $async.Future<$1.GetPasswordPolicyResponse> getPasswordPolicy(
      $pb.ServerContext ctx, $1.GetPasswordPolicyRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'Login':
        return $3.LoginRequest();
      case 'Logout':
        return $3.LogoutRequest();
      case 'WhoAmI':
        return $3.WhoAmIRequest();
      case 'ChangePassword':
        return $3.ChangePasswordRequest();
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
        return login(ctx, request as $3.LoginRequest);
      case 'Logout':
        return logout(ctx, request as $3.LogoutRequest);
      case 'WhoAmI':
        return whoAmI(ctx, request as $3.WhoAmIRequest);
      case 'ChangePassword':
        return changePassword(ctx, request as $3.ChangePasswordRequest);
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
