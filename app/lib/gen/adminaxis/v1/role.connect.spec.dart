//
//  Generated code. Do not modify.
//  source: adminaxis/v1/role.proto
//

import "package:connectrpc/connect.dart" as connect;
import "role.pb.dart" as adminaxisv1role;

/// RoleService manages AdminAxis roles (docs/architektura/plan-backendu.md,
/// section 7, "Uprawnienia – model RBAC"). Permissions are defined in code by
/// modules; roles are data: a name with the "AA" prefix and a set of
/// permissions. A user's permissions are the union of the permissions of all
/// their roles; a role is granted by membership in the directory group of the
/// same name.
/// Built-in roles cannot be deleted: SuperAdmin (account 0 only, never
/// assignable, not editable) and AAAdmin (editable by SuperAdmin only).
abstract final class RoleService {
  /// Fully-qualified name of the RoleService service.
  static const name = 'adminaxis.v1.RoleService';

  /// ListPermissions returns the permission catalogue, grouped by module.
  static const listPermissions = connect.Spec(
    '/$name/ListPermissions',
    connect.StreamType.unary,
    adminaxisv1role.ListPermissionsRequest.new,
    adminaxisv1role.ListPermissionsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ListRoles returns all roles, built-in ones first.
  static const listRoles = connect.Spec(
    '/$name/ListRoles',
    connect.StreamType.unary,
    adminaxisv1role.ListRolesRequest.new,
    adminaxisv1role.ListRolesResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetRole returns one role by name.
  static const getRole = connect.Spec(
    '/$name/GetRole',
    connect.StreamType.unary,
    adminaxisv1role.GetRoleRequest.new,
    adminaxisv1role.GetRoleResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CreateRole adds a role. The caller must have every permission it grants.
  static const createRole = connect.Spec(
    '/$name/CreateRole',
    connect.StreamType.unary,
    adminaxisv1role.CreateRoleRequest.new,
    adminaxisv1role.CreateRoleResponse.new,
  );

  /// UpdateRole changes the fields named in update_mask. The caller must have
  /// every permission the role grants before and after the change.
  static const updateRole = connect.Spec(
    '/$name/UpdateRole',
    connect.StreamType.unary,
    adminaxisv1role.UpdateRoleRequest.new,
    adminaxisv1role.UpdateRoleResponse.new,
  );

  /// DeleteRole removes a role; in the internal directory its group too.
  static const deleteRole = connect.Spec(
    '/$name/DeleteRole',
    connect.StreamType.unary,
    adminaxisv1role.DeleteRoleRequest.new,
    adminaxisv1role.DeleteRoleResponse.new,
  );
}
