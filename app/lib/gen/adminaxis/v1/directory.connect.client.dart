//
//  Generated code. Do not modify.
//  source: adminaxis/v1/directory.proto
//

import "package:connectrpc/connect.dart" as connect;
import "directory.pb.dart" as adminaxisv1directory;
import "directory.connect.spec.dart" as specs;

/// DirectoryService configures where AdminAxis users come from. Choosing the
/// user directory is the first configuration step: until then only account 0
/// can log in and every other service answers FAILED_PRECONDITION.
extension type DirectoryServiceClient (connect.Transport _transport) {
  /// GetDirectorySettings returns the configured user directory.
  Future<adminaxisv1directory.GetDirectorySettingsResponse> getDirectorySettings(
    adminaxisv1directory.GetDirectorySettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.DirectoryService.getDirectorySettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ConfigureDirectory chooses the user directory (SuperAdmin only). An
  /// external directory is tested before anything is saved. The mode is
  /// chosen once; afterwards only an external directory's settings can be
  /// changed (e.g. a new service account password). Leaving mode 1 is a
  /// separate migration.
  Future<adminaxisv1directory.ConfigureDirectoryResponse> configureDirectory(
    adminaxisv1directory.ConfigureDirectoryRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.DirectoryService.configureDirectory,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateLoginPattern sets how logins of new accounts are made from the
  /// name (UserService.ProposeUsername). SuperAdmin only. With validate_only
  /// nothing is saved: the answer only shows examples.
  Future<adminaxisv1directory.UpdateLoginPatternResponse> updateLoginPattern(
    adminaxisv1directory.UpdateLoginPatternRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.DirectoryService.updateLoginPattern,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateEmailPattern sets whether e-mail addresses of new accounts are
  /// made automatically (CreateUser without email). SuperAdmin only.
  Future<adminaxisv1directory.UpdateEmailPatternResponse> updateEmailPattern(
    adminaxisv1directory.UpdateEmailPatternRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.DirectoryService.updateEmailPattern,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
