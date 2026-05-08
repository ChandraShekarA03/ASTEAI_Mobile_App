import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../core/models/workspace_access.dart';
import '../../core/models/workspace_permissions.dart';
import '../admin/admin_dashboard_page.dart';
import '../admin/admin_review_page.dart';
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
          content: [AdminReviewPage()],
        ),
        const WorkspaceTab(
          path: '/admin/users',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.admin}, requiresActive: true),
          label: 'Analytics',
          icon: Icons.analytics_rounded,
          title: 'Admin Dashboard',
          subtitle: 'Marketplace activity, retention, and financial visibility.',
          content: [AdminDashboardPage()],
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
