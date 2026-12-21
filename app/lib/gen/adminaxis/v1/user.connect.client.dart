//
//  Generated code. Do not modify.
//  source: adminaxis/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as adminaxisv1user;
import "user.connect.spec.dart" as specs;

/// UserService manages user accounts in the directory. Every method requires
/// a permission of the "users" module (see RoleService).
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

  /// ProposeUsername makes a free login from the name by the login pattern
  /// (DirectoryService.UpdateLoginPattern); taken logins get a number. In
  /// Active Directory "free" means in the whole domain.
  Future<adminaxisv1user.ProposeUsernameResponse> proposeUsername(
    adminaxisv1user.ProposeUsernameRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.proposeUsername,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateUserRoles replaces the AdminAxis roles of a user. In Active
  /// Directory: membership in the role groups of the start branch.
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

  /// UpdateUser changes the details named in update_mask.
  Future<adminaxisv1user.UpdateUserResponse> updateUser(
    adminaxisv1user.UpdateUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.updateUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResetUserPassword sets a permanent password typed by the person
  /// standing next to the administrator (permanent must be true). Temporary
  /// passwords set by an administrator were replaced by links e-mailed to
  /// the person (PasswordResetService.SendPasswordResetLink, 21.12.2026).
  Future<adminaxisv1user.ResetUserPasswordResponse> resetUserPassword(
    adminaxisv1user.ResetUserPasswordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.resetUserPassword,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DisableUser blocks logging in without deleting the account.
  Future<adminaxisv1user.DisableUserResponse> disableUser(
    adminaxisv1user.DisableUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.disableUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EnableUser lets a disabled account log in again; in Active Directory it
  /// also unlocks an account locked after too many wrong passwords.
  Future<adminaxisv1user.EnableUserResponse> enableUser(
    adminaxisv1user.EnableUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.enableUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteUser removes an account. Only a disabled account can be deleted.
  Future<adminaxisv1user.DeleteUserResponse> deleteUser(
    adminaxisv1user.DeleteUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.deleteUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListUserContainers returns the organizational units inside the start
  /// branch where accounts can be created (Active Directory only).
  Future<adminaxisv1user.ListUserContainersResponse> listUserContainers(
    adminaxisv1user.ListUserContainersRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.listUserContainers,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateMyProfile changes the caller's own data (self-service). Each
  /// field needs its own permission: "mobile" – self.edit_mobile. Name and
  /// job title go through change requests (later); the password through
  /// AuthService.ChangePassword.
  Future<adminaxisv1user.UpdateMyProfileResponse> updateMyProfile(
    adminaxisv1user.UpdateMyProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.updateMyProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
