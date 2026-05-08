import 'app_session.dart';
import 'user_role.dart';

enum WorkspaceCapability {
  projects,
  proposals,
  contracts,
  messages,
  wallet,
  finance,
  services,
  products,
  queue,
  users,
  analytics,
}

class WorkspaceCapabilityEntry {
  const WorkspaceCapabilityEntry({
    required this.capability,
    required this.title,
    required this.description,
  });

  final WorkspaceCapability capability;
  final String title;
  final String description;
}

class WorkspacePermissions {
  static bool canAccess(AppSession session, WorkspaceCapability capability) {
    if (session.status == AccountStatus.deleted || session.isAccessBlocked) {
      return false;
    }

    if (session.status != AccountStatus.active) {
      return false;
    }

    switch (capability) {
      case WorkspaceCapability.projects:
        return session.role == UserRole.buyer;
      case WorkspaceCapability.proposals:
        return session.role == UserRole.expert && session.isVerified;
      case WorkspaceCapability.contracts:
        return session.role == UserRole.buyer || session.role == UserRole.expert || session.role == UserRole.admin;
      case WorkspaceCapability.messages:
        return session.role == UserRole.buyer || session.role == UserRole.expert || session.role == UserRole.admin;
      case WorkspaceCapability.wallet:
        return session.role == UserRole.buyer || session.role == UserRole.expert || session.role == UserRole.admin;
      case WorkspaceCapability.finance:
        return session.role == UserRole.admin;
      case WorkspaceCapability.services:
        return session.role == UserRole.expert && session.isVerified;
      case WorkspaceCapability.products:
        return session.role == UserRole.expert && session.isVerified;
      case WorkspaceCapability.queue:
      case WorkspaceCapability.users:
      case WorkspaceCapability.analytics:
        return session.role == UserRole.admin;
    }
  }

  static String reason(AppSession session, WorkspaceCapability capability) {
    if (session.status == AccountStatus.deleted) {
      return 'Deleted accounts must register again.';
    }

    if (session.isAccessBlocked) {
      return 'This account is suspended or banned.';
    }

    if (session.status != AccountStatus.active) {
      return 'This action unlocks after account approval.';
    }

    switch (capability) {
      case WorkspaceCapability.projects:
        return 'Only buyers can create and manage projects.';
      case WorkspaceCapability.proposals:
        return 'Experts must be verified before submitting proposals.';
      case WorkspaceCapability.contracts:
        return 'Contracts are available to buyers, experts, and admins.';
      case WorkspaceCapability.messages:
        return 'Messaging is enabled for approved marketplace roles.';
      case WorkspaceCapability.wallet:
        return 'Wallet actions are enabled for approved marketplace roles.';
      case WorkspaceCapability.finance:
        return 'Only admins can view platform finance.';
      case WorkspaceCapability.services:
        return 'Experts must be verified before managing services.';
      case WorkspaceCapability.products:
        return 'Experts must be verified before managing products.';
      case WorkspaceCapability.queue:
        return 'Only admins can review the moderation queue.';
      case WorkspaceCapability.users:
        return 'Only admins can manage users.';
      case WorkspaceCapability.analytics:
        return 'Only admins can view analytics.';
    }
  }
}
