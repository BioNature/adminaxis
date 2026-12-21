// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/password_reset.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'password_reset.pb.dart' as $1;
import 'password_reset.pbjson.dart';

export 'password_reset.pb.dart';

abstract class PasswordResetServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetPasswordResetOptionsResponse> getPasswordResetOptions(
      $pb.ServerContext ctx, $1.GetPasswordResetOptionsRequest request);
  $async.Future<$1.SendPasswordResetLinkResponse> sendPasswordResetLink(
      $pb.ServerContext ctx, $1.SendPasswordResetLinkRequest request);
  $async.Future<$1.StartSmsPasswordResetResponse> startSmsPasswordReset(
      $pb.ServerContext ctx, $1.StartSmsPasswordResetRequest request);
  $async.Future<$1.VerifySmsPasswordResetResponse> verifySmsPasswordReset(
      $pb.ServerContext ctx, $1.VerifySmsPasswordResetRequest request);
  $async.Future<$1.GetPasswordResetResponse> getPasswordReset(
      $pb.ServerContext ctx, $1.GetPasswordResetRequest request);
  $async.Future<$1.CompletePasswordResetResponse> completePasswordReset(
      $pb.ServerContext ctx, $1.CompletePasswordResetRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetPasswordResetOptions':
        return $1.GetPasswordResetOptionsRequest();
      case 'SendPasswordResetLink':
        return $1.SendPasswordResetLinkRequest();
      case 'StartSmsPasswordReset':
        return $1.StartSmsPasswordResetRequest();
      case 'VerifySmsPasswordReset':
        return $1.VerifySmsPasswordResetRequest();
      case 'GetPasswordReset':
        return $1.GetPasswordResetRequest();
      case 'CompletePasswordReset':
        return $1.CompletePasswordResetRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetPasswordResetOptions':
        return getPasswordResetOptions(
            ctx, request as $1.GetPasswordResetOptionsRequest);
      case 'SendPasswordResetLink':
        return sendPasswordResetLink(
            ctx, request as $1.SendPasswordResetLinkRequest);
      case 'StartSmsPasswordReset':
        return startSmsPasswordReset(
            ctx, request as $1.StartSmsPasswordResetRequest);
      case 'VerifySmsPasswordReset':
        return verifySmsPasswordReset(
            ctx, request as $1.VerifySmsPasswordResetRequest);
      case 'GetPasswordReset':
        return getPasswordReset(ctx, request as $1.GetPasswordResetRequest);
      case 'CompletePasswordReset':
        return completePasswordReset(
            ctx, request as $1.CompletePasswordResetRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      PasswordResetServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => PasswordResetServiceBase$messageJson;
}
