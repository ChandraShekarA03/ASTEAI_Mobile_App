import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/project_opportunity.dart';
import '../../core/services/project_opportunity_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';
import 'opportunity_detail_page.dart';

final expertOpportunitiesProvider = FutureProvider.autoDispose<List<ProjectOpportunity>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoOpportunities();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoOpportunities();
  }

  return ProjectOpportunityRepository(Supabase.instance.client).listOpportunities(expertId: session.userId!);
});

List<ProjectOpportunity> _demoOpportunities() => [
  ProjectOpportunity(
    id: '1',
    title: 'UI refresh for marketplace',
    summary: 'Modern redesign of existing marketplace with improved mobile experience.',
    budgetMin: 2000,
    budgetMax: 2400,
    duration: '2-3 weeks',
    skillsTags: ['UI Design', 'Figma', 'Mobile'],
    proposalCount: 8,
    isUrgent: false,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    buyerVerified: true,
  ),
  ProjectOpportunity(
    id: '2',
    title: 'Mobile app QA support',
    summary: 'Testing and QA for a new mobile application across iOS and Android platforms.',
    budgetMin: 900,
    budgetMax: 1100,
    duration: '1 week',
    skillsTags: ['QA Testing', 'Mobile', 'Testing Automation'],
    proposalCount: 2,
    isUrgent: true,
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    buyerVerified: true,
  ),
  ProjectOpportunity(
    id: '3',
    title: 'Backend API development',
    summary: 'Build REST APIs for user authentication and data management systems.',
    budgetMin: 3500,
    budgetMax: 5000,
    duration: '4-6 weeks',
    skillsTags: ['Node.js', 'REST API', 'PostgreSQL'],
    proposalCount: 12,
    isUrgent: false,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    buyerVerified: true,
  ),
];

class ExpertOpportunitiesPage extends ConsumerWidget {
  const ExpertOpportunitiesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunitiesAsync = ref.watch(expertOpportunitiesProvider);
    final body = opportunitiesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded),
                const SizedBox(height: 8),
                const Text('Could not load opportunities'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (opportunities) {
        if (opportunities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No opportunities available', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Check back soon for new projects', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.all(16),
          itemCount: opportunities.length,
          itemBuilder: (context, index) {
            final opportunity = opportunities[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => OpportunityDetailPage(opportunity: opportunity),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opportunity.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  opportunity.summary,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (opportunity.isUrgent)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Urgent',
                                style: TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '\$${opportunity.budgetMin.toStringAsFixed(0)} - \$${opportunity.budgetMax.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(width: 16),
                          Text(opportunity.duration, style: Theme.of(context).textTheme.bodySmall),
                          const Spacer(),
                          Text(
                            '${opportunity.proposalCount} proposals',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: opportunity.skillsTags
                            .map((skill) => Chip(
                                  label: Text(skill),
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                      if (opportunity.buyerVerified)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, size: 16, color: Colors.green),
                              const SizedBox(width: 4),
                              Text('Verified buyer', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.green)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunities'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertOpportunitiesProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }
}
