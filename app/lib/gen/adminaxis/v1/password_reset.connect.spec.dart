//
//  Generated code. Do not modify.
//  source: adminaxis/v1/password_reset.proto
//

import "package:connectrpc/connect.dart" as connect;
import "password_reset.pb.dart" as adminaxisv1password_reset;

/// PasswordResetService lets people set a new password themselves:
///   - an administrator (users.reset_password) sends a link to the address
///     in the person's account data (SendPasswordResetLink); the link works
///     once, for an hour;
///   - on the login screen a person asks for a code by SMS to the mobile
///     number in their account data (StartSmsPasswordReset), types it in
///     (VerifySmsPasswordReset) and sets the password. Not for account 0,
///     people with role AAAdmin and accounts AdminAxis may not change
///     (domain administrators).
/// Both end in CompletePasswordReset with a reset token; the new password is
/// the person's own (no change at the next login). All methods but
/// SendPasswordResetLink need no session.
abstract final class PasswordResetService {
  /// Fully-qualified name of the PasswordResetService service.
  static const name = 'adminaxis.v1.PasswordResetService';

  /// GetPasswordResetOptions tells which ways work now (for the login
  /// screen and the account details).
  static const getPasswordResetOptions = connect.Spec(
    '/$name/GetPasswordResetOptions',
    connect.StreamType.unary,
    adminaxisv1password_reset.GetPasswordResetOptionsRequest.new,
    adminaxisv1password_reset.GetPasswordResetOptionsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SendPasswordResetLink e-mails a link to set a new password
  /// (users.reset_password; the same accounts as other changes).
  static const sendPasswordResetLink = connect.Spec(
    '/$name/SendPasswordResetLink',
    connect.StreamType.unary,
    adminaxisv1password_reset.SendPasswordResetLinkRequest.new,
    adminaxisv1password_reset.SendPasswordResetLinkResponse.new,
  );

  /// StartSmsPasswordReset sends a 6-digit code to the person's mobile
  /// number. The answer is the same whether or not the account exists or
  /// may use it, so it does not reveal accounts; the SMS goes out in the
  /// background.
  static const startSmsPasswordReset = connect.Spec(
    '/$name/StartSmsPasswordReset',
    connect.StreamType.unary,
    adminaxisv1password_reset.StartSmsPasswordResetRequest.new,
    adminaxisv1password_reset.StartSmsPasswordResetResponse.new,
  );

  /// VerifySmsPasswordReset exchanges the code for a reset token. A code
  /// works for 10 minutes and 5 tries.
  static const verifySmsPasswordReset = connect.Spec(
    '/$name/VerifySmsPasswordReset',
    connect.StreamType.unary,
    adminaxisv1password_reset.VerifySmsPasswordResetRequest.new,
    adminaxisv1password_reset.VerifySmsPasswordResetResponse.new,
  );

  /// GetPasswordReset tells whose a reset token is (for the form opened
  /// from a link).
  static const getPasswordReset = connect.Spec(
    '/$name/GetPasswordReset',
    connect.StreamType.unary,
    adminaxisv1password_reset.GetPasswordResetRequest.new,
    adminaxisv1password_reset.GetPasswordResetResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CompletePasswordReset sets the new password and uses up the token.
  static const completePasswordReset = connect.Spec(
    '/$name/CompletePasswordReset',
    connect.StreamType.unary,
    adminaxisv1password_reset.CompletePasswordResetRequest.new,
    adminaxisv1password_reset.CompletePasswordResetResponse.new,
  );
}
