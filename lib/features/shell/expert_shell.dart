import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../core/models/workspace_access.dart';
import '../../core/models/workspace_permissions.dart';
import '../expert/expert_earnings_page.dart';
import '../expert/expert_opportunities_page.dart';
import '../expert/expert_proposals_page.dart';
import '../expert/expert_products_page.dart';
import '../expert/expert_services_page.dart';
import 'workspace_shell.dart';

class ExpertShell extends StatelessWidget {
  const ExpertShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return WorkspaceShell(
      initialIndex: initialIndex,
      title: 'Expert Workspace',
      subtitle: 'Opportunities, proposals, services, products, and earnings.',
      stats: [
        ('Earnings', r'$4,820'),
        ('Proposals', '18'),
        ('Contracts', '5'),
        ('Rank', 'Top 12%'),
      ],
      capabilities: [
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.proposals,
          title: 'Submit proposals',
          description: 'Verified experts can apply to open projects.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.messages,
          title: 'Use messaging',
          description: 'Experts can chat with approved buyers and admins.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.contracts,
          title: 'Manage contracts',
          description: 'Experts can work inside active contracts and revisions.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.wallet,
          title: 'Use wallet',
          description: 'Experts can view earnings and payout state.',
        ),
      ],
      tabs: [
        const WorkspaceTab(
          path: '/expert',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.expert}),
          label: 'Home',
          icon: Icons.dashboard_rounded,
          title: 'Expert dashboard',
          subtitle: 'Find work, monitor reputation, and keep delivery moving.',
          content: [
            ListTile(title: Text('Recommended jobs'), subtitle: Text('Matched to design and operations skills.')),
            ListTile(title: Text('Proposal health'), subtitle: Text('18 sent, 5 active conversations.')),
            ListTile(title: Text('Reputation'), subtitle: Text('Top 12% rank and trusted profile.')),
          ],
        ),
        const WorkspaceTab(
          path: '/expert/proposals',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.expert}, requiresVerified: true, requiresActive: true),
          label: 'Proposals',
          icon: Icons.description_rounded,
          title: 'Expert proposals',
          subtitle: 'Submit new bids and monitor all proposal statuses.',
          content: [ExpertProposalsPage(embedded: true)],
        ),
        const WorkspaceTab(
          path: '/expert/opportunities',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.expert}, requiresVerified: true, requiresActive: true),
          label: 'Opportunities',
          icon: Icons.search_rounded,
          title: 'Work opportunities',
          subtitle: 'Projects and discovery paths filtered by skill, rate, and trust.',
          content: [ExpertOpportunitiesPage(embedded: true)],
        ),
        const WorkspaceTab(
          path: '/expert/services',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.expert}, requiresVerified: true, requiresActive: true),
          label: 'Marketplace',
          icon: Icons.storefront_rounded,
          title: 'Services & Products',
          subtitle: 'Manage your fixed-scope offers and digital assets.',
          content: [
            ExpertServicesPage(embedded: true),
            Divider(height: 32),
            ExpertProductsPage(),
          ],
        ),
        const WorkspaceTab(
          path: '/expert/earnings',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.expert}, requiresActive: true),
          label: 'Earnings',
          icon: Icons.payments_rounded,
          title: 'Expert earnings',
          subtitle: 'Track payout, contract income, and completed work.',
          content: [ExpertEarningsPage(embedded: true)],
        ),
      ],
    );
  }
}
