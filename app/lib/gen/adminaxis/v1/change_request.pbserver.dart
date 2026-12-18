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

import 'package:protobuf/protobuf.dart' as $pb;

import 'change_request.pb.dart' as $3;
import 'change_request.pbjson.dart';

export 'change_request.pb.dart';

abstract class ChangeRequestServiceBase extends $pb.GeneratedService {
  $async.Future<$3.CreateChangeRequestResponse> createChangeRequest(
      $pb.ServerContext ctx, $3.CreateChangeRequestRequest request);
  $async.Future<$3.ListChangeRequestsResponse> listChangeRequests(
      $pb.ServerContext ctx, $3.ListChangeRequestsRequest request);
  $async.Future<$3.ApproveChangeRequestResponse> approveChangeRequest(
      $pb.ServerContext ctx, $3.ApproveChangeRequestRequest request);
  $async.Future<$3.RejectChangeRequestResponse> rejectChangeRequest(
      $pb.ServerContext ctx, $3.RejectChangeRequestRequest request);
  $async.Future<$3.CancelChangeRequestResponse> cancelChangeRequest(
      $pb.ServerContext ctx, $3.CancelChangeRequestRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateChangeRequest':
        return $3.CreateChangeRequestRequest();
      case 'ListChangeRequests':
        return $3.ListChangeRequestsRequest();
      case 'ApproveChangeRequest':
        return $3.ApproveChangeRequestRequest();
      case 'RejectChangeRequest':
        return $3.RejectChangeRequestRequest();
      case 'CancelChangeRequest':
        return $3.CancelChangeRequestRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateChangeRequest':
        return createChangeRequest(
            ctx, request as $3.CreateChangeRequestRequest);
      case 'ListChangeRequests':
        return listChangeRequests(ctx, request as $3.ListChangeRequestsRequest);
      case 'ApproveChangeRequest':
        return approveChangeRequest(
            ctx, request as $3.ApproveChangeRequestRequest);
      case 'RejectChangeRequest':
        return rejectChangeRequest(
            ctx, request as $3.RejectChangeRequestRequest);
      case 'CancelChangeRequest':
        return cancelChangeRequest(
            ctx, request as $3.CancelChangeRequestRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      ChangeRequestServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ChangeRequestServiceBase$messageJson;
}
