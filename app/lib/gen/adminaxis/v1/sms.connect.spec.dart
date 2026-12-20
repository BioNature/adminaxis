//
//  Generated code. Do not modify.
//  source: adminaxis/v1/sms.proto
//

import "package:connectrpc/connect.dart" as connect;
import "sms.pb.dart" as adminaxisv1sms;

/// SmsService is the SMS module: text messages sent through a gateway (an
/// LTE router, an Internet SMS service…) by a Python script that follows the
/// AdminAxis SMS script standard (sms/README.md in the repository).
/// The module is initialized by account 0 only: the script, the gateway
/// address and its optional login and password are given, a test message
/// with a code goes to a phone number, and the module works only after that
/// code is typed in (ConfirmSmsSetup). Sending needs the sms.send
/// permission, the history sms.history.
abstract final class SmsService {
  /// Fully-qualified name of the SmsService service.
  static const name = 'adminaxis.v1.SmsService';

  /// GetSmsStatus tells whether the module works and how it is set up (never
  /// the password). Anyone with an SMS permission may ask; the pending
  /// initialization is shown to account 0 only.
  static const getSmsStatus = connect.Spec(
    '/$name/GetSmsStatus',
    connect.StreamType.unary,
    adminaxisv1sms.GetSmsStatusRequest.new,
    adminaxisv1sms.GetSmsStatusResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// StartSmsSetup runs the script with a test message containing a 6-digit
  /// code. When the script reports the message as sent, the setup waits for
  /// the code (ConfirmSmsSetup); an active setup keeps working until then.
  /// Account 0 only.
  static const startSmsSetup = connect.Spec(
    '/$name/StartSmsSetup',
    connect.StreamType.unary,
    adminaxisv1sms.StartSmsSetupRequest.new,
    adminaxisv1sms.StartSmsSetupResponse.new,
  );

  /// ConfirmSmsSetup activates the pending setup when the code matches.
  /// Account 0 only.
  static const confirmSmsSetup = connect.Spec(
    '/$name/ConfirmSmsSetup',
    connect.StreamType.unary,
    adminaxisv1sms.ConfirmSmsSetupRequest.new,
    adminaxisv1sms.ConfirmSmsSetupResponse.new,
  );

  /// CancelSmsSetup drops the pending setup. Account 0 only.
  static const cancelSmsSetup = connect.Spec(
    '/$name/CancelSmsSetup',
    connect.StreamType.unary,
    adminaxisv1sms.CancelSmsSetupRequest.new,
    adminaxisv1sms.CancelSmsSetupResponse.new,
  );

  /// ListSmsContacts lists the accounts that have a mobile number, to choose
  /// recipients from (sms.send).
  static const listSmsContacts = connect.Spec(
    '/$name/ListSmsContacts',
    connect.StreamType.unary,
    adminaxisv1sms.ListSmsContactsRequest.new,
    adminaxisv1sms.ListSmsContactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SendSms sends one message to accounts and typed numbers (sms.send). It
  /// returns when the script has finished; the result of every number is in
  /// the answer and in the history.
  static const sendSms = connect.Spec(
    '/$name/SendSms',
    connect.StreamType.unary,
    adminaxisv1sms.SendSmsRequest.new,
    adminaxisv1sms.SendSmsResponse.new,
  );

  /// ListSentSms returns the history of sent messages, newest first
  /// (sms.history).
  static const listSentSms = connect.Spec(
    '/$name/ListSentSms',
    connect.StreamType.unary,
    adminaxisv1sms.ListSentSmsRequest.new,
    adminaxisv1sms.ListSentSmsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );
}
