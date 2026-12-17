//
//  Generated code. Do not modify.
//  source: adminaxis/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as adminaxisv1user;

/// UserService manages user accounts in the directory (in-memory for now,
/// OpenLDAP later). Every method requires a valid session; CreateUser
/// additionally requires an administrator.
abstract final class UserService {
  /// Fully-qualified name of the UserService service.
  static const name = 'adminaxis.v1.UserService';

  /// ListUsers returns all user accounts.
  static const listUsers = connect.Spec(
    '/$name/ListUsers',
    connect.StreamType.unary,
    adminaxisv1user.ListUsersRequest.new,
    adminaxisv1user.ListUsersResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetUser returns one user account by username.
  static const getUser = connect.Spec(
    '/$name/GetUser',
    connect.StreamType.unary,
    adminaxisv1user.GetUserRequest.new,
    adminaxisv1user.GetUserResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CreateUser adds a new user account.
  static const createUser = connect.Spec(
    '/$name/CreateUser',
    connect.StreamType.unary,
    adminaxisv1user.CreateUserRequest.new,
    adminaxisv1user.CreateUserResponse.new,
  );

  /// UpdateUserRoles replaces the AdminAxis roles of a user.
  static const updateUserRoles = connect.Spec(
    '/$name/UpdateUserRoles',
    connect.StreamType.unary,
    adminaxisv1user.UpdateUserRolesRequest.new,
    adminaxisv1user.UpdateUserRolesResponse.new,
  );
}
