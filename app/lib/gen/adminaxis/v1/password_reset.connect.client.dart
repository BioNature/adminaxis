//
//  Generated code. Do not modify.
//  source: adminaxis/v1/password_reset.proto
//

import "package:connectrpc/connect.dart" as connect;
import "password_reset.pb.dart" as adminaxisv1password_reset;
import "password_reset.connect.spec.dart" as specs;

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
extension type PasswordResetServiceClient (connect.Transport _transport) {
  /// GetPasswordResetOptions tells which ways work now (for the login
  /// screen and the account details).
  Future<adminaxisv1password_reset.GetPasswordResetOptionsResponse> getPasswordResetOptions(
    adminaxisv1password_reset.GetPasswordResetOptionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.getPasswordResetOptions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendPasswordResetLink e-mails a link to set a new password
  /// (users.reset_password; the same accounts as other changes).
  Future<adminaxisv1password_reset.SendPasswordResetLinkResponse> sendPasswordResetLink(
    adminaxisv1password_reset.SendPasswordResetLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.sendPasswordResetLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StartSmsPasswordReset sends a 6-digit code to the person's mobile
  /// number. The answer is the same whether or not the account exists or
  /// may use it, so it does not reveal accounts; the SMS goes out in the
  /// background.
  Future<adminaxisv1password_reset.StartSmsPasswordResetResponse> startSmsPasswordReset(
    adminaxisv1password_reset.StartSmsPasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.startSmsPasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifySmsPasswordReset exchanges the code for a reset token. A code
  /// works for 10 minutes and 5 tries.
  Future<adminaxisv1password_reset.VerifySmsPasswordResetResponse> verifySmsPasswordReset(
    adminaxisv1password_reset.VerifySmsPasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.verifySmsPasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetPasswordReset tells whose a reset token is (for the form opened
  /// from a link).
  Future<adminaxisv1password_reset.GetPasswordResetResponse> getPasswordReset(
    adminaxisv1password_reset.GetPasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.getPasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CompletePasswordReset sets the new password and uses up the token.
  Future<adminaxisv1password_reset.CompletePasswordResetResponse> completePasswordReset(
    adminaxisv1password_reset.CompletePasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.PasswordResetService.completePasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
