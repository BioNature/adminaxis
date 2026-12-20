//
//  Generated code. Do not modify.
//  source: adminaxis/v1/sms.proto
//

import "package:connectrpc/connect.dart" as connect;
import "sms.pb.dart" as adminaxisv1sms;
import "sms.connect.spec.dart" as specs;

/// SmsService is the SMS module: text messages sent through a gateway (an
/// LTE router, an Internet SMS service…) by a Python script that follows the
/// AdminAxis SMS script standard (sms/README.md in the repository).
/// The module is initialized by account 0 only: the script, the gateway
/// address and its optional login and password are given, a test message
/// with a code goes to a phone number, and the module works only after that
/// code is typed in (ConfirmSmsSetup). Sending needs the sms.send
/// permission, the history sms.history.
extension type SmsServiceClient (connect.Transport _transport) {
  /// GetSmsStatus tells whether the module works and how it is set up (never
  /// the password). Anyone with an SMS permission may ask; the pending
  /// initialization is shown to account 0 only.
  Future<adminaxisv1sms.GetSmsStatusResponse> getSmsStatus(
    adminaxisv1sms.GetSmsStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.getSmsStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StartSmsSetup runs the script with a test message containing a 6-digit
  /// code. When the script reports the message as sent, the setup waits for
  /// the code (ConfirmSmsSetup); an active setup keeps working until then.
  /// Account 0 only.
  Future<adminaxisv1sms.StartSmsSetupResponse> startSmsSetup(
    adminaxisv1sms.StartSmsSetupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.startSmsSetup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfirmSmsSetup activates the pending setup when the code matches.
  /// Account 0 only.
  Future<adminaxisv1sms.ConfirmSmsSetupResponse> confirmSmsSetup(
    adminaxisv1sms.ConfirmSmsSetupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.confirmSmsSetup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CancelSmsSetup drops the pending setup. Account 0 only.
  Future<adminaxisv1sms.CancelSmsSetupResponse> cancelSmsSetup(
    adminaxisv1sms.CancelSmsSetupRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.cancelSmsSetup,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListSmsContacts lists the accounts that have a mobile number, to choose
  /// recipients from (sms.send).
  Future<adminaxisv1sms.ListSmsContactsResponse> listSmsContacts(
    adminaxisv1sms.ListSmsContactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.listSmsContacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendSms sends one message to accounts and typed numbers (sms.send). It
  /// returns when the script has finished; the result of every number is in
  /// the answer and in the history.
  Future<adminaxisv1sms.SendSmsResponse> sendSms(
    adminaxisv1sms.SendSmsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.sendSms,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListSentSms returns the history of sent messages, newest first
  /// (sms.history).
  Future<adminaxisv1sms.ListSentSmsResponse> listSentSms(
    adminaxisv1sms.ListSentSmsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SmsService.listSentSms,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
