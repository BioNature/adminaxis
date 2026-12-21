// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/mail.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'mail.pb.dart' as $1;
import 'mail.pbjson.dart';

export 'mail.pb.dart';

abstract class MailServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetMailSettingsResponse> getMailSettings(
      $pb.ServerContext ctx, $1.GetMailSettingsRequest request);
  $async.Future<$1.UpdateMailSettingsResponse> updateMailSettings(
      $pb.ServerContext ctx, $1.UpdateMailSettingsRequest request);
  $async.Future<$1.SendTestMailResponse> sendTestMail(
      $pb.ServerContext ctx, $1.SendTestMailRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetMailSettings':
        return $1.GetMailSettingsRequest();
      case 'UpdateMailSettings':
        return $1.UpdateMailSettingsRequest();
      case 'SendTestMail':
        return $1.SendTestMailRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetMailSettings':
        return getMailSettings(ctx, request as $1.GetMailSettingsRequest);
      case 'UpdateMailSettings':
        return updateMailSettings(ctx, request as $1.UpdateMailSettingsRequest);
      case 'SendTestMail':
        return sendTestMail(ctx, request as $1.SendTestMailRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => MailServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MailServiceBase$messageJson;
}
