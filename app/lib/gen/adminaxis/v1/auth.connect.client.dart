//
//  Generated code. Do not modify.
//  source: adminaxis/v1/auth.proto
//

import "package:connectrpc/connect.dart" as connect;
import "auth.pb.dart" as adminaxisv1auth;
import "auth.connect.spec.dart" as specs;

/// AuthService handles sessions. Login is the only method callable without a
/// session.
/// Temporary session model (to be replaced together with the identity layer):
/// Login returns a random session token and also sets it as an HttpOnly
/// cookie. Clients send it back either as the cookie (web panel) or as
/// "Authorization: Bearer <token>" (CLI).
extension type AuthServiceClient (connect.Transport _transport) {
  /// Login checks the username and password and opens a session.
  Future<adminaxisv1auth.LoginResponse> login(
    adminaxisv1auth.LoginRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AuthService.login,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Logout ends the current session.
  Future<adminaxisv1auth.LogoutResponse> logout(
    adminaxisv1auth.LogoutRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AuthService.logout,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// WhoAmI returns the user of the current session.
  Future<adminaxisv1auth.WhoAmIResponse> whoAmI(
    adminaxisv1auth.WhoAmIRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.AuthService.whoAmI,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
