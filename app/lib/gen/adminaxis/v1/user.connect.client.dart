//
//  Generated code. Do not modify.
//  source: adminaxis/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as adminaxisv1user;
import "user.connect.spec.dart" as specs;

/// UserService manages user accounts in the directory (in-memory for now,
/// OpenLDAP later). Every method requires a valid session; CreateUser
/// additionally requires an administrator.
extension type UserServiceClient (connect.Transport _transport) {
  /// ListUsers returns all user accounts.
  Future<adminaxisv1user.ListUsersResponse> listUsers(
    adminaxisv1user.ListUsersRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.listUsers,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetUser returns one user account by username.
  Future<adminaxisv1user.GetUserResponse> getUser(
    adminaxisv1user.GetUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.getUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateUser adds a new user account.
  Future<adminaxisv1user.CreateUserResponse> createUser(
    adminaxisv1user.CreateUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.createUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateUserRoles replaces the AdminAxis roles of a user.
  Future<adminaxisv1user.UpdateUserRolesResponse> updateUserRoles(
    adminaxisv1user.UpdateUserRolesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.updateUserRoles,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
