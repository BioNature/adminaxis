//
//  Generated code. Do not modify.
//  source: adminaxis/v1/auth.proto
//

import "package:connectrpc/connect.dart" as connect;
import "auth.pb.dart" as adminaxisv1auth;

/// AuthService handles sessions. Login is the only method callable without a
/// session.
/// Temporary session model (to be replaced together with the identity layer):
/// Login returns a random session token and also sets it as an HttpOnly
/// cookie. Clients send it back either as the cookie (web panel) or as
/// "Authorization: Bearer <token>" (CLI).
abstract final class AuthService {
  /// Fully-qualified name of the AuthService service.
  static const name = 'adminaxis.v1.AuthService';

  /// Login checks the username and password and opens a session.
  static const login = connect.Spec(
    '/$name/Login',
    connect.StreamType.unary,
    adminaxisv1auth.LoginRequest.new,
    adminaxisv1auth.LoginResponse.new,
  );

  /// Logout ends the current session.
  static const logout = connect.Spec(
    '/$name/Logout',
    connect.StreamType.unary,
    adminaxisv1auth.LogoutRequest.new,
    adminaxisv1auth.LogoutResponse.new,
  );

  /// WhoAmI returns the user of the current session.
  static const whoAmI = connect.Spec(
    '/$name/WhoAmI',
    connect.StreamType.unary,
    adminaxisv1auth.WhoAmIRequest.new,
    adminaxisv1auth.WhoAmIResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );
}
