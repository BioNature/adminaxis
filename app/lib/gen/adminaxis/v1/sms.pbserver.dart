// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/sms.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'sms.pb.dart' as $1;
import 'sms.pbjson.dart';

export 'sms.pb.dart';

abstract class SmsServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetSmsStatusResponse> getSmsStatus(
      $pb.ServerContext ctx, $1.GetSmsStatusRequest request);
  $async.Future<$1.StartSmsSetupResponse> startSmsSetup(
      $pb.ServerContext ctx, $1.StartSmsSetupRequest request);
  $async.Future<$1.ConfirmSmsSetupResponse> confirmSmsSetup(
      $pb.ServerContext ctx, $1.ConfirmSmsSetupRequest request);
  $async.Future<$1.CancelSmsSetupResponse> cancelSmsSetup(
      $pb.ServerContext ctx, $1.CancelSmsSetupRequest request);
  $async.Future<$1.ListSmsContactsResponse> listSmsContacts(
      $pb.ServerContext ctx, $1.ListSmsContactsRequest request);
  $async.Future<$1.SendSmsResponse> sendSms(
      $pb.ServerContext ctx, $1.SendSmsRequest request);
  $async.Future<$1.ListSentSmsResponse> listSentSms(
      $pb.ServerContext ctx, $1.ListSentSmsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetSmsStatus':
        return $1.GetSmsStatusRequest();
      case 'StartSmsSetup':
        return $1.StartSmsSetupRequest();
      case 'ConfirmSmsSetup':
        return $1.ConfirmSmsSetupRequest();
      case 'CancelSmsSetup':
        return $1.CancelSmsSetupRequest();
      case 'ListSmsContacts':
        return $1.ListSmsContactsRequest();
      case 'SendSms':
        return $1.SendSmsRequest();
      case 'ListSentSms':
        return $1.ListSentSmsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetSmsStatus':
        return getSmsStatus(ctx, request as $1.GetSmsStatusRequest);
      case 'StartSmsSetup':
        return startSmsSetup(ctx, request as $1.StartSmsSetupRequest);
      case 'ConfirmSmsSetup':
        return confirmSmsSetup(ctx, request as $1.ConfirmSmsSetupRequest);
      case 'CancelSmsSetup':
        return cancelSmsSetup(ctx, request as $1.CancelSmsSetupRequest);
      case 'ListSmsContacts':
        return listSmsContacts(ctx, request as $1.ListSmsContactsRequest);
      case 'SendSms':
        return sendSms(ctx, request as $1.SendSmsRequest);
      case 'ListSentSms':
        return listSentSms(ctx, request as $1.ListSentSmsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => SmsServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => SmsServiceBase$messageJson;
}
