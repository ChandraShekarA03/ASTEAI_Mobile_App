import 'app_session.dart';
import 'user_role.dart';

class WorkspaceAccessRule {
  const WorkspaceAccessRule({
    this.allowedRoles,
    this.requiresVerified = false,
    this.requiresActive = false,
  });

  final Set<UserRole>? allowedRoles;
  final bool requiresVerified;
  final bool requiresActive;

  bool canAccess(AppSession session) {
    if (session.role == UserRole.anonymous) {
      return false;
    }

    if (allowedRoles != null && !allowedRoles!.contains(session.role)) {
      return false;
    }

    if (requiresActive && session.status != AccountStatus.active) {
      return false;
    }

    if (requiresVerified && !session.isVerified) {
      return false;
    }

    return !session.isAccessBlocked && session.status != AccountStatus.deleted;
  }
}
