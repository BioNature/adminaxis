//
//  Generated code. Do not modify.
//  source: adminaxis/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as adminaxisv1user;

/// UserService manages user accounts in the directory. Every method requires
/// a permission of the "users" module (see RoleService).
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

  /// ProposeUsername makes a free login from the name by the login pattern
  /// (DirectoryService.UpdateLoginPattern); taken logins get a number. In
  /// Active Directory "free" means in the whole domain.
  static const proposeUsername = connect.Spec(
    '/$name/ProposeUsername',
    connect.StreamType.unary,
    adminaxisv1user.ProposeUsernameRequest.new,
    adminaxisv1user.ProposeUsernameResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UpdateUserRoles replaces the AdminAxis roles of a user. In Active
  /// Directory: membership in the role groups of the start branch.
  static const updateUserRoles = connect.Spec(
    '/$name/UpdateUserRoles',
    connect.StreamType.unary,
    adminaxisv1user.UpdateUserRolesRequest.new,
    adminaxisv1user.UpdateUserRolesResponse.new,
  );

  /// UpdateUser changes the details named in update_mask.
  static const updateUser = connect.Spec(
    '/$name/UpdateUser',
    connect.StreamType.unary,
    adminaxisv1user.UpdateUserRequest.new,
    adminaxisv1user.UpdateUserResponse.new,
  );

  /// ResetUserPassword sets a permanent password typed by the person
  /// standing next to the administrator (permanent must be true). Temporary
  /// passwords set by an administrator were replaced by links e-mailed to
  /// the person (PasswordResetService.SendPasswordResetLink, 21.12.2026).
  static const resetUserPassword = connect.Spec(
    '/$name/ResetUserPassword',
    connect.StreamType.unary,
    adminaxisv1user.ResetUserPasswordRequest.new,
    adminaxisv1user.ResetUserPasswordResponse.new,
  );

  /// DisableUser blocks logging in without deleting the account.
  static const disableUser = connect.Spec(
    '/$name/DisableUser',
    connect.StreamType.unary,
    adminaxisv1user.DisableUserRequest.new,
    adminaxisv1user.DisableUserResponse.new,
  );

  /// EnableUser lets a disabled account log in again; in Active Directory it
  /// also unlocks an account locked after too many wrong passwords.
  static const enableUser = connect.Spec(
    '/$name/EnableUser',
    connect.StreamType.unary,
    adminaxisv1user.EnableUserRequest.new,
    adminaxisv1user.EnableUserResponse.new,
  );

  /// DeleteUser removes an account. Only a disabled account can be deleted.
  static const deleteUser = connect.Spec(
    '/$name/DeleteUser',
    connect.StreamType.unary,
    adminaxisv1user.DeleteUserRequest.new,
    adminaxisv1user.DeleteUserResponse.new,
  );

  /// ListUserContainers returns the organizational units inside the start
  /// branch where accounts can be created (Active Directory only).
  static const listUserContainers = connect.Spec(
    '/$name/ListUserContainers',
    connect.StreamType.unary,
    adminaxisv1user.ListUserContainersRequest.new,
    adminaxisv1user.ListUserContainersResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UpdateMyProfile changes the caller's own data (self-service). Each
  /// field needs its own permission: "mobile" – self.edit_mobile. Name and
  /// job title go through change requests (later); the password through
  /// AuthService.ChangePassword.
  static const updateMyProfile = connect.Spec(
    '/$name/UpdateMyProfile',
    connect.StreamType.unary,
    adminaxisv1user.UpdateMyProfileRequest.new,
    adminaxisv1user.UpdateMyProfileResponse.new,
  );
}
