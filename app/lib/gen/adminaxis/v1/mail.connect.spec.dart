//
//  Generated code. Do not modify.
//  source: adminaxis/v1/mail.proto
//

import "package:connectrpc/connect.dart" as connect;
import "mail.pb.dart" as adminaxisv1mail;

/// MailService is the outgoing mail of AdminAxis: the company's SMTP server
/// through which it sends e-mails (links to set a new password). Account 0
/// only.
abstract final class MailService {
  /// Fully-qualified name of the MailService service.
  static const name = 'adminaxis.v1.MailService';

  /// GetMailSettings returns the settings (never the password).
  static const getMailSettings = connect.Spec(
    '/$name/GetMailSettings',
    connect.StreamType.unary,
    adminaxisv1mail.GetMailSettingsRequest.new,
    adminaxisv1mail.GetMailSettingsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UpdateMailSettings saves the settings after connecting to the server
  /// and logging in (nothing is sent): a server that cannot be reached or a
  /// wrong password is reported and nothing is saved.
  static const updateMailSettings = connect.Spec(
    '/$name/UpdateMailSettings',
    connect.StreamType.unary,
    adminaxisv1mail.UpdateMailSettingsRequest.new,
    adminaxisv1mail.UpdateMailSettingsResponse.new,
  );

  /// SendTestMail sends a short test e-mail with the saved settings.
  static const sendTestMail = connect.Spec(
    '/$name/SendTestMail',
    connect.StreamType.unary,
    adminaxisv1mail.SendTestMailRequest.new,
    adminaxisv1mail.SendTestMailResponse.new,
  );
}
