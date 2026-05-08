import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/buyer_project.dart';
import '../../core/services/buyer_project_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';
import 'create_project_page.dart';
import 'buyer_project_detail_page.dart';

final buyerProjectsProvider = FutureProvider.autoDispose<List<BuyerProject>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoProjects();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoProjects();
  }

  return BuyerProjectRepository(Supabase.instance.client).listProjects(ownerId: session.userId!);
});

class BuyerProjectsPanel extends ConsumerWidget {
  const BuyerProjectsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(buyerProjectsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Projects backed by Supabase',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CreateProjectPage()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Project'),
            ),
            TextButton.icon(
              onPressed: () => ref.invalidate(buyerProjectsProvider),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'This list comes from the buyer_projects table and falls back to local demo records when Supabase is not configured.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        projectsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.error_outline_rounded),
              title: const Text('Could not load projects'),
              subtitle: Text(error.toString()),
            ),
          ),
          data: (projects) {
            if (projects.isEmpty) {
              return const ListTile(
                leading: Icon(Icons.work_outline_rounded),
                title: Text('No projects yet'),
                subtitle: Text('Create the first buyer project once the backend table is populated.'),
              );
            }

            return Column(
              children: projects
                  .map(
                    (project) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => BuyerProjectDetailPage(project: project)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      project.title,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ),
                                  _StatusChip(status: project.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(project.summary.isEmpty ? 'No summary provided yet.' : project.summary),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _ProjectMetaChip(
                                    icon: Icons.payments_outlined,
                                    label: '\$${project.budgetMin.toStringAsFixed(0)} - \$${project.budgetMax.toStringAsFixed(0)}',
                                  ),
                                  _ProjectMetaChip(
                                    icon: Icons.campaign_outlined,
                                    label: '${project.proposalCount} proposals',
                                  ),
                                  _ProjectMetaChip(
                                    icon: Icons.update_outlined,
                                    label: _formatRelativeTime(project.updatedAt),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}

class _ProjectMetaChip extends StatelessWidget {
  const _ProjectMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

List<BuyerProject> _demoProjects() {
  final now = DateTime.now();
  return [
    BuyerProject(
      id: 'demo-project-1',
      ownerId: 'demo',
      title: 'Mobile redesign',
      summary: 'Refresh the onboarding and workspace visuals for the mobile app.',
      status: 'draft',
      budgetMin: 2500,
      budgetMax: 5000,
      proposalCount: 4,
      updatedAt: now.subtract(const Duration(hours: 5)),
    ),
    BuyerProject(
      id: 'demo-project-2',
      ownerId: 'demo',
      title: 'API integration',
      summary: 'Connect Supabase-backed workflows for auth and marketplace data.',
      status: 'open',
      budgetMin: 4000,
      budgetMax: 7000,
      proposalCount: 9,
      updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
    ),
    BuyerProject(
      id: 'demo-project-3',
      ownerId: 'demo',
      title: 'Marketplace cleanup',
      summary: 'Close out open tasks and prepare for the first production launch.',
      status: 'active',
      budgetMin: 1000,
      budgetMax: 1800,
      proposalCount: 2,
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
  ];
}

String _formatRelativeTime(DateTime value) {
  final delta = DateTime.now().difference(value);
  if (delta.inMinutes < 60) {
    final minutes = delta.inMinutes.clamp(1, 59);
    return '$minutes m ago';
  }
  if (delta.inHours < 24) {
    return '${delta.inHours} h ago';
  }
  return '${delta.inDays} d ago';
}