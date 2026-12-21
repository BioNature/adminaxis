//
//  Generated code. Do not modify.
//  source: adminaxis/v1/certificate.proto
//

import "package:connectrpc/connect.dart" as connect;
import "certificate.pb.dart" as adminaxisv1certificate;

/// CertificateService is the company certificate authority (step-ca in k3s):
/// a root CA whose private key is kept offline by the administrator and an
/// intermediate CA that issues certificates for names in the company domain.
/// Initializing is account 0's and takes two steps:
/// InitializeCertificateAuthority creates both CAs and hands over the root
/// key (encrypted with the administrator's password) once; the server does
/// not keep it. ConfirmCertificateAuthority takes the saved file back with
/// its password: only when it matches does the CA start working, so the key
/// is not lost on the first day.
abstract final class CertificateService {
  /// Fully-qualified name of the CertificateService service.
  static const name = 'adminaxis.v1.CertificateService';

  /// GetCertificateAuthority returns the state of the CA and its root
  /// certificate (to install on computers). Any signed-in person.
  static const getCertificateAuthority = connect.Spec(
    '/$name/GetCertificateAuthority',
    connect.StreamType.unary,
    adminaxisv1certificate.GetCertificateAuthorityRequest.new,
    adminaxisv1certificate.GetCertificateAuthorityResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// InitializeCertificateAuthority creates the root and the intermediate
  /// CA (SuperAdmin only). Allowed until the CA is active; a pending
  /// initialization is replaced.
  static const initializeCertificateAuthority = connect.Spec(
    '/$name/InitializeCertificateAuthority',
    connect.StreamType.unary,
    adminaxisv1certificate.InitializeCertificateAuthorityRequest.new,
    adminaxisv1certificate.InitializeCertificateAuthorityResponse.new,
  );

  /// ConfirmCertificateAuthority checks the saved root key and starts the
  /// CA: step-ca is deployed and the Control Plane gets its HTTPS
  /// certificate from it (SuperAdmin only).
  static const confirmCertificateAuthority = connect.Spec(
    '/$name/ConfirmCertificateAuthority',
    connect.StreamType.unary,
    adminaxisv1certificate.ConfirmCertificateAuthorityRequest.new,
    adminaxisv1certificate.ConfirmCertificateAuthorityResponse.new,
  );

  /// CancelCertificateAuthority drops a pending initialization (SuperAdmin
  /// only). An active CA cannot be removed here.
  static const cancelCertificateAuthority = connect.Spec(
    '/$name/CancelCertificateAuthority',
    connect.StreamType.unary,
    adminaxisv1certificate.CancelCertificateAuthorityRequest.new,
    adminaxisv1certificate.CancelCertificateAuthorityResponse.new,
  );
}
