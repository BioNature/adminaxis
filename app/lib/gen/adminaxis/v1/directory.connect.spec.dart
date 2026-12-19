//
//  Generated code. Do not modify.
//  source: adminaxis/v1/directory.proto
//

import "package:connectrpc/connect.dart" as connect;
import "directory.pb.dart" as adminaxisv1directory;

/// DirectoryService configures where AdminAxis users come from. Choosing the
/// user directory is the first configuration step: until then only account 0
/// can log in and every other service answers FAILED_PRECONDITION.
abstract final class DirectoryService {
  /// Fully-qualified name of the DirectoryService service.
  static const name = 'adminaxis.v1.DirectoryService';

  /// GetDirectorySettings returns the configured user directory.
  static const getDirectorySettings = connect.Spec(
    '/$name/GetDirectorySettings',
    connect.StreamType.unary,
    adminaxisv1directory.GetDirectorySettingsRequest.new,
    adminaxisv1directory.GetDirectorySettingsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ConfigureDirectory chooses the user directory (SuperAdmin only). An
  /// external directory is tested before anything is saved. The mode is
  /// chosen once; afterwards only an external directory's settings can be
  /// changed (e.g. a new service account password). Leaving mode 1 is a
  /// separate migration.
  static const configureDirectory = connect.Spec(
    '/$name/ConfigureDirectory',
    connect.StreamType.unary,
    adminaxisv1directory.ConfigureDirectoryRequest.new,
    adminaxisv1directory.ConfigureDirectoryResponse.new,
  );

  /// UpdateLoginPattern sets how logins of new accounts are made from the
  /// name (UserService.ProposeUsername). SuperAdmin only. With validate_only
  /// nothing is saved: the answer only shows examples.
  static const updateLoginPattern = connect.Spec(
    '/$name/UpdateLoginPattern',
    connect.StreamType.unary,
    adminaxisv1directory.UpdateLoginPatternRequest.new,
    adminaxisv1directory.UpdateLoginPatternResponse.new,
  );

  /// UpdateEmailPattern sets whether e-mail addresses of new accounts are
  /// made automatically (CreateUser without email). SuperAdmin only.
  static const updateEmailPattern = connect.Spec(
    '/$name/UpdateEmailPattern',
    connect.StreamType.unary,
    adminaxisv1directory.UpdateEmailPatternRequest.new,
    adminaxisv1directory.UpdateEmailPatternResponse.new,
  );
}
