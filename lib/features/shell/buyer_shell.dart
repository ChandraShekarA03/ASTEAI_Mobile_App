import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../core/models/workspace_access.dart';
import '../../core/models/workspace_permissions.dart';
import '../buyer/buyer_wallet_page.dart';
import '../buyer/messages_page.dart';
import '../buyer/buyer_projects_panel.dart';
import '../buyer/proposals_list_page.dart';
import 'workspace_shell.dart';

class BuyerShell extends StatelessWidget {
  const BuyerShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return WorkspaceShell(
      initialIndex: initialIndex,
      title: 'Buyer Workspace',
      subtitle: 'Projects, proposals, contracts, messages, and wallet state.',
      stats: [
        ('Active projects', '4'),
        ('Proposals', '12'),
        ('Contracts', '3'),
        ('Wallet', r'$4,498'),
      ],
      capabilities: [
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.projects,
          title: 'Create and manage projects',
          description: 'Buyers can draft, publish, and track projects.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.proposals,
          title: 'Review proposals',
          description: 'Buyers can compare expert proposals and select candidates.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.contracts,
          title: 'Create contracts',
          description: 'Buyers can turn selected work into signed contracts.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.messages,
          title: 'Use messaging',
          description: 'Buyers can chat with approved experts.',
        ),
        const WorkspaceCapabilityEntry(
          capability: WorkspaceCapability.wallet,
          title: 'Use wallet',
          description: 'Buyers can fund escrow, view spend, and release payments.',
        ),
      ],
      tabs: [
        const WorkspaceTab(
          path: '/buyer',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.buyer}),
          label: 'Home',
          icon: Icons.home_rounded,
          title: 'Buyer dashboard',
          subtitle: 'What you are building, who is working, and what needs attention next.',
          content: [
            ListTile(title: Text('Active projects'), subtitle: Text('Track open work and milestones.')),
            ListTile(title: Text('Pending proposals'), subtitle: Text('Review expert candidates.')),
            ListTile(title: Text('Wallet activity'), subtitle: Text('Monitor spend and invoices.')),
          ],
        ),
        const WorkspaceTab(
          path: '/buyer/projects',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.buyer}, requiresActive: true),
          label: 'Projects',
          icon: Icons.workspaces_rounded,
          title: 'Project pipeline',
          subtitle: 'Drafts, open jobs, active engagements, and completed work.',
          content: [BuyerProjectsPanel()],
        ),
        const WorkspaceTab(
          path: '/buyer/proposals',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.buyer}, requiresActive: true),
          label: 'Proposals',
          icon: Icons.description_rounded,
          title: 'Buyer proposals',
          subtitle: 'Review expert bids, compare timelines, and decide next hires.',
          content: [ProposalsListPage(embedded: true)],
        ),
        const WorkspaceTab(
          path: '/buyer/messages',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.buyer}, requiresActive: true),
          label: 'Messages',
          icon: Icons.chat_bubble_rounded,
          title: 'Buyer messages',
          subtitle: 'Chat with experts, track updates, and resolve questions.',
          content: [BuyerMessagesPage(embedded: true)],
        ),
        const WorkspaceTab(
          path: '/buyer/wallet',
          access: WorkspaceAccessRule(allowedRoles: {UserRole.buyer}, requiresActive: true),
          label: 'Wallet',
          icon: Icons.account_balance_wallet_rounded,
          title: 'Buyer wallet',
          subtitle: 'Balances, escrow, invoice release, and spending summary.',
          content: [BuyerWalletPage(embedded: true)],
        ),
      ],
    );
  }
}
