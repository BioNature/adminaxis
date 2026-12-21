import '../gen/adminaxis/v1/auth.pb.dart';
import '../gen/adminaxis/v1/user.pb.dart';

/// Permission names from the API (backend/internal/rbac). The panel uses
/// them only to show or hide things; the server checks every call anyway.
class Perm {
  static const selfEditMobile = 'self.edit_mobile';
  static const selfRequestChanges = 'self.request_changes';
  static const usersView = 'users.view';
  static const usersSetRoles = 'users.set_roles';
  static const rolesView = 'roles.view';
  static const usersCreate = 'users.create';
  static const usersEdit = 'users.edit';
  static const usersResetPassword = 'users.reset_password';
  static const usersDisable = 'users.disable';
  static const usersDelete = 'users.delete';
  static const smsSend = 'sms.send';
  static const smsHistory = 'sms.history';
  static const caView = 'ca.view';
}

/// The person logged in: their account and what they may do.
class Me {
  Me(this.user, Iterable<String> permissions) : permissions = Set.unmodifiable(permissions);

  factory Me.fromWhoAmI(WhoAmIResponse r) => Me(r.user, r.permissions);
  factory Me.fromLogin(LoginResponse r) => Me(r.user, r.permissions);

  final User user;
  final Set<String> permissions;

  bool may(String permission) => permissions.contains(permission);

  Me withUser(User u) => Me(u, permissions);
}
