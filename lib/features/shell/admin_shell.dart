import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../core/models/workspace_access.dart';
import '../../core/models/workspace_permissions.dart';
import 'workspace_shell.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return WorkspaceShell(
      initialIndex: initialIndex,
      title: 'Admin Control Center',
      subtitle: 'Users, verification, disputes, moderation, financial visibility, and analytics.',
      stats: [
        ('Pending reviews', '27'),
        ('Disputes', '4'),
        ('Reports', '11'),
        ('Risk flags', '3'),
      ],
      capabilities: [
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.contracts,
          title: 'Oversee contracts',
          description: 'Admins can inspect, pause, and resolve contract issues.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.messages,
          title: 'Use messaging',
          description: 'Admins can join moderation and support conversations.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.finance,
          title: 'View financial activity',
          description: 'Admins can inspect balances, holds, and payments.',
        ),
      ],
      tabs: [
        const WorkspaceTab(
          path: '/admin',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.admin}),
          label: 'Queue',
          icon: Icons.inbox_rounded,
          title: 'Admin queue',
          subtitle: 'Pending reviews, verifications, disputes, and moderation tasks.',
          content: [
            ListTile(title: Text('Expert verification'), subtitle: Text('12 profiles waiting for review.')),
            ListTile(title: Text('Dispute queue'), subtitle: Text('4 active cases need attention.')),
          ],
        ),
        const WorkspaceTab(
          path: '/admin/users',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.admin}, requiresActive: true),
          label: 'Users',
          icon: Icons.people_alt_rounded,
          title: 'User governance',
          subtitle: 'Review accounts, status changes, and trust signals.',
          content: [
            ListTile(title: Text('Suspended account audit'), subtitle: Text('3 records flagged for escalation.')),
            ListTile(title: Text('Buyer approvals'), subtitle: Text('7 users pending access review.')),
          ],
        ),
        const WorkspaceTab(
          path: '/admin/finance',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.admin}, requiresActive: true),
          label: 'Finance',
          icon: Icons.account_balance_rounded,
          title: 'Platform finance',
          subtitle: 'Payments, wallet movement, and escrow visibility.',
          content: [
            ListTile(title: Text('Escrow holds'), subtitle: Text(r'$18,400 currently protected.')),
            ListTile(title: Text('Fees tracked'), subtitle: Text(r'$2,930 platform revenue this month.')),
          ],
        ),
        const WorkspaceTab(
          path: '/admin/analytics',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.admin}, requiresActive: true),
          label: 'Analytics',
          icon: Icons.analytics_rounded,
          title: 'Admin analytics',
          subtitle: 'Marketplace activity, retention, and zero-result searches.',
          content: [
            ListTile(title: Text('Zero-result searches'), subtitle: Text('9 terms surfaced for outreach opportunities.')),
            ListTile(title: Text('Content moderation'), subtitle: Text('11 reports reviewed in the last 24 hours.')),
          ],
        ),
      ],
    );
  }
}
