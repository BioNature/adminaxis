//
//  Generated code. Do not modify.
//  source: adminaxis/v1/certificate.proto
//

import "package:connectrpc/connect.dart" as connect;
import "certificate.pb.dart" as adminaxisv1certificate;
import "certificate.connect.spec.dart" as specs;

/// CertificateService is the company certificate authority (step-ca in k3s):
/// a root CA whose private key is kept offline by the administrator and an
/// intermediate CA that issues certificates for names in the company domain.
/// Initializing is account 0's and takes two steps:
/// InitializeCertificateAuthority creates both CAs and hands over the root
/// key (encrypted with the administrator's password) once; the server does
/// not keep it. ConfirmCertificateAuthority takes the saved file back with
/// its password: only when it matches does the CA start working, so the key
/// is not lost on the first day.
extension type CertificateServiceClient (connect.Transport _transport) {
  /// GetCertificateAuthority returns the state of the CA and its root
  /// certificate (to install on computers). Any signed-in person.
  Future<adminaxisv1certificate.GetCertificateAuthorityResponse> getCertificateAuthority(
    adminaxisv1certificate.GetCertificateAuthorityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CertificateService.getCertificateAuthority,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// InitializeCertificateAuthority creates the root and the intermediate
  /// CA (SuperAdmin only). Allowed until the CA is active; a pending
  /// initialization is replaced.
  Future<adminaxisv1certificate.InitializeCertificateAuthorityResponse> initializeCertificateAuthority(
    adminaxisv1certificate.InitializeCertificateAuthorityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CertificateService.initializeCertificateAuthority,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmCertificateAuthority checks the saved root key and starts the
  /// CA: step-ca is deployed and the Control Plane gets its HTTPS
  /// certificate from it (SuperAdmin only).
  Future<adminaxisv1certificate.ConfirmCertificateAuthorityResponse> confirmCertificateAuthority(
    adminaxisv1certificate.ConfirmCertificateAuthorityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CertificateService.confirmCertificateAuthority,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CancelCertificateAuthority drops a pending initialization (SuperAdmin
  /// only). An active CA cannot be removed here.
  Future<adminaxisv1certificate.CancelCertificateAuthorityResponse> cancelCertificateAuthority(
    adminaxisv1certificate.CancelCertificateAuthorityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.CertificateService.cancelCertificateAuthority,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
