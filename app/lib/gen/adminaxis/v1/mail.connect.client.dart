//
//  Generated code. Do not modify.
//  source: adminaxis/v1/mail.proto
//

import "package:connectrpc/connect.dart" as connect;
import "mail.pb.dart" as adminaxisv1mail;
import "mail.connect.spec.dart" as specs;

/// MailService is the outgoing mail of AdminAxis: the company's SMTP server
/// through which it sends e-mails (links to set a new password). Account 0
/// only.
extension type MailServiceClient (connect.Transport _transport) {
  /// GetMailSettings returns the settings (never the password).
  Future<adminaxisv1mail.GetMailSettingsResponse> getMailSettings(
    adminaxisv1mail.GetMailSettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MailService.getMailSettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateMailSettings saves the settings after connecting to the server
  /// and logging in (nothing is sent): a server that cannot be reached or a
  /// wrong password is reported and nothing is saved.
  Future<adminaxisv1mail.UpdateMailSettingsResponse> updateMailSettings(
    adminaxisv1mail.UpdateMailSettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MailService.updateMailSettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendTestMail sends a short test e-mail with the saved settings.
  Future<adminaxisv1mail.SendTestMailResponse> sendTestMail(
    adminaxisv1mail.SendTestMailRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MailService.sendTestMail,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
