// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/directory.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'directory.pb.dart' as $1;
import 'directory.pbjson.dart';

export 'directory.pb.dart';

abstract class DirectoryServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetDirectorySettingsResponse> getDirectorySettings(
      $pb.ServerContext ctx, $1.GetDirectorySettingsRequest request);
  $async.Future<$1.ConfigureDirectoryResponse> configureDirectory(
      $pb.ServerContext ctx, $1.ConfigureDirectoryRequest request);
  $async.Future<$1.UpdateLoginPatternResponse> updateLoginPattern(
      $pb.ServerContext ctx, $1.UpdateLoginPatternRequest request);
  $async.Future<$1.UpdateEmailPatternResponse> updateEmailPattern(
      $pb.ServerContext ctx, $1.UpdateEmailPatternRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetDirectorySettings':
        return $1.GetDirectorySettingsRequest();
      case 'ConfigureDirectory':
        return $1.ConfigureDirectoryRequest();
      case 'UpdateLoginPattern':
        return $1.UpdateLoginPatternRequest();
      case 'UpdateEmailPattern':
        return $1.UpdateEmailPatternRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetDirectorySettings':
        return getDirectorySettings(
            ctx, request as $1.GetDirectorySettingsRequest);
      case 'ConfigureDirectory':
        return configureDirectory(ctx, request as $1.ConfigureDirectoryRequest);
      case 'UpdateLoginPattern':
        return updateLoginPattern(ctx, request as $1.UpdateLoginPatternRequest);
      case 'UpdateEmailPattern':
        return updateEmailPattern(ctx, request as $1.UpdateEmailPatternRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => DirectoryServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => DirectoryServiceBase$messageJson;
}
