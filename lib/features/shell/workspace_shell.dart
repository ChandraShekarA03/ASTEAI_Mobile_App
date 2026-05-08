import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/models/workspace_permissions.dart';
import '../../core/models/workspace_access.dart';
import '../session/session_controller.dart';

class WorkspaceTab {
  const WorkspaceTab({
    required this.path,
    required this.label,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.content,
    this.access = const WorkspaceAccessRule(),
  });

  final String path;
  final String label;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> content;
  final WorkspaceAccessRule access;
}

class WorkspaceShell extends ConsumerStatefulWidget {
  const WorkspaceShell({
    super.key,
    required this.initialIndex,
    required this.title,
    required this.subtitle,
    required this.stats,
    required this.capabilities,
    required this.tabs,
  });

  final int initialIndex;
  final String title;
  final String subtitle;
  final List<(String, String)> stats;
  final List<WorkspaceCapabilityEntry> capabilities;
  final List<WorkspaceTab> tabs;

  @override
  ConsumerState<WorkspaceShell> createState() => _WorkspaceShellState();
}

class _WorkspaceShellState extends ConsumerState<WorkspaceShell> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant WorkspaceShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
    final visibleTabs = widget.tabs.where((tab) => tab.access.canAccess(session)).toList();
    final lockedTabs = widget.tabs.length - visibleTabs.length;
    final selectedIndex = visibleTabs.isEmpty ? 0 : currentIndex.clamp(0, visibleTabs.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (session.role == UserRole.admin)
            PopupMenuButton<UserRole>(
              tooltip: 'Switch role',
              onSelected: (role) => _switchRole(context, role),
              itemBuilder: (context) => const [
                PopupMenuItem(value: UserRole.buyer, child: Text('Switch to buyer')),
                PopupMenuItem(value: UserRole.expert, child: Text('Switch to expert')),
                PopupMenuItem(value: UserRole.admin, child: Text('Keep admin')),
              ],
              icon: const Icon(Icons.swap_horiz_rounded),
            ),
          IconButton(
            tooltip: 'Refresh workspace',
            onPressed: () {},
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(sessionControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _WorkspaceHeader(
            title: widget.title,
            subtitle: widget.subtitle,
            session: session,
          ),
          if (lockedTabs > 0) ...[
            const SizedBox(height: 16),
            _AccessNotice(lockedTabs: lockedTabs),
          ],
          if (widget.capabilities.isNotEmpty) ...[
            const SizedBox(height: 16),
            _PermissionCard(capabilities: widget.capabilities, session: session),
          ],
          const SizedBox(height: 20),
          GridView.builder(
            itemCount: widget.stats.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final stat = widget.stats[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(stat.$1, style: Theme.of(context).textTheme.bodyMedium),
                      Text(stat.$2, style: Theme.of(context).textTheme.headlineMedium),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(visibleTabs.isEmpty ? 'Locked features' : visibleTabs[selectedIndex].title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    visibleTabs.isEmpty
                        ? 'Complete the required verification or account state to unlock workspace features.'
                        : visibleTabs[selectedIndex].subtitle,
                  ),
                  const SizedBox(height: 16),
                  if (visibleTabs.isEmpty)
                    const ListTile(
                      leading: Icon(Icons.lock_rounded),
                      title: Text('No actions available yet'),
                      subtitle: Text('Your current role or status blocks these features.'),
                    )
                  else
                    ...visibleTabs[selectedIndex].content,
                ],
              ),
            ),
          ),
          if (visibleTabs.isNotEmpty) ...[
            const SizedBox(height: 20),
            NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => currentIndex = index);
                context.go(visibleTabs[index].path);
              },
              destinations: visibleTabs
                  .map(
                    (tab) => NavigationDestination(
                      icon: Icon(tab.icon),
                      label: tab.label,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _switchRole(BuildContext context, UserRole role) async {
    try {
      await ref.read(sessionControllerProvider.notifier).updateRole(role);
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Role switched to ${role.label}.')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({
    required this.title,
    required this.subtitle,
    required this.session,
  });

  final String title;
  final String subtitle;
  final AppSession session;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(subtitle),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(label: session.role.label),
            _Tag(label: session.languageCode.toUpperCase()),
            _Tag(label: session.currencyCode),
            _Tag(label: session.isVerified ? 'Verified' : 'Unverified'),
          ],
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}

class _AccessNotice extends StatelessWidget {
  const _AccessNotice({required this.lockedTabs});

  final int lockedTabs;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: const Icon(Icons.verified_user_outlined),
        title: const Text('Some features are locked'),
        subtitle: Text('$lockedTabs sections are hidden until your account status or verification changes.'),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.capabilities,
    required this.session,
  });

  final List<WorkspaceCapabilityEntry> capabilities;
  final AppSession session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Marketplace permissions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...capabilities.map(
              (entry) {
                final allowed = WorkspacePermissions.canAccess(session, entry.capability);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    allowed ? Icons.check_circle_rounded : Icons.lock_rounded,
                    color: allowed ? Colors.greenAccent : Theme.of(context).colorScheme.outline,
                  ),
                  title: Text(entry.title),
                  subtitle: Text(
                    allowed ? entry.description : WorkspacePermissions.reason(session, entry.capability),
                  ),
                  trailing: Text(
                    allowed ? 'Allowed' : 'Locked',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}