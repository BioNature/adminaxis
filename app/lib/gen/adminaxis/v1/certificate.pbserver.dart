// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/certificate.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'certificate.pb.dart' as $1;
import 'certificate.pbjson.dart';

export 'certificate.pb.dart';

abstract class CertificateServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetCertificateAuthorityResponse> getCertificateAuthority(
      $pb.ServerContext ctx, $1.GetCertificateAuthorityRequest request);
  $async.Future<$1.InitializeCertificateAuthorityResponse>
      initializeCertificateAuthority($pb.ServerContext ctx,
          $1.InitializeCertificateAuthorityRequest request);
  $async.Future<$1.ConfirmCertificateAuthorityResponse>
      confirmCertificateAuthority(
          $pb.ServerContext ctx, $1.ConfirmCertificateAuthorityRequest request);
  $async.Future<$1.CancelCertificateAuthorityResponse>
      cancelCertificateAuthority(
          $pb.ServerContext ctx, $1.CancelCertificateAuthorityRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetCertificateAuthority':
        return $1.GetCertificateAuthorityRequest();
      case 'InitializeCertificateAuthority':
        return $1.InitializeCertificateAuthorityRequest();
      case 'ConfirmCertificateAuthority':
        return $1.ConfirmCertificateAuthorityRequest();
      case 'CancelCertificateAuthority':
        return $1.CancelCertificateAuthorityRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetCertificateAuthority':
        return getCertificateAuthority(
            ctx, request as $1.GetCertificateAuthorityRequest);
      case 'InitializeCertificateAuthority':
        return initializeCertificateAuthority(
            ctx, request as $1.InitializeCertificateAuthorityRequest);
      case 'ConfirmCertificateAuthority':
        return confirmCertificateAuthority(
            ctx, request as $1.ConfirmCertificateAuthorityRequest);
      case 'CancelCertificateAuthority':
        return cancelCertificateAuthority(
            ctx, request as $1.CancelCertificateAuthorityRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      CertificateServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => CertificateServiceBase$messageJson;
}
