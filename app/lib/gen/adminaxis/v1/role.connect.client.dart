//
//  Generated code. Do not modify.
//  source: adminaxis/v1/role.proto
//

import "package:connectrpc/connect.dart" as connect;
import "role.pb.dart" as adminaxisv1role;
import "role.connect.spec.dart" as specs;

/// RoleService manages AdminAxis roles (docs/architektura/plan-backendu.md,
/// section 7, "Uprawnienia – model RBAC"). Permissions are defined in code by
/// modules; roles are data: a name with the "AA" prefix and a set of
/// permissions. A user's permissions are the union of the permissions of all
/// their roles; a role is granted by membership in the directory group of the
/// same name.
/// Built-in roles cannot be deleted: SuperAdmin (account 0 only, never
/// assignable, not editable) and AAAdmin (editable by SuperAdmin only).
extension type RoleServiceClient (connect.Transport _transport) {
  /// ListPermissions returns the permission catalogue, grouped by module.
  Future<adminaxisv1role.ListPermissionsResponse> listPermissions(
    adminaxisv1role.ListPermissionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.listPermissions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListRoles returns all roles, built-in ones first.
  Future<adminaxisv1role.ListRolesResponse> listRoles(
    adminaxisv1role.ListRolesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.listRoles,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetRole returns one role by name.
  Future<adminaxisv1role.GetRoleResponse> getRole(
    adminaxisv1role.GetRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.getRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateRole adds a role. The caller must have every permission it grants.
  Future<adminaxisv1role.CreateRoleResponse> createRole(
    adminaxisv1role.CreateRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.createRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UpdateRole changes the fields named in update_mask. The caller must have
  /// every permission the role grants before and after the change.
  Future<adminaxisv1role.UpdateRoleResponse> updateRole(
    adminaxisv1role.UpdateRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.updateRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteRole removes a role; in the internal directory its group too.
  Future<adminaxisv1role.DeleteRoleResponse> deleteRole(
    adminaxisv1role.DeleteRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RoleService.deleteRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
