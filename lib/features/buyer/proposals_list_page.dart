import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/buyer_proposal.dart';
import '../../core/services/buyer_proposal_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final buyerProposalsProvider = FutureProvider.autoDispose<List<BuyerProposal>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoProposals();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoProposals();
  }

  return BuyerProposalRepository(Supabase.instance.client).listProposalsForOwner(ownerId: session.userId!);
});

List<BuyerProposal> _demoProposals() => [
  BuyerProposal(
    id: '1',
    projectId: 'proj-1',
    expertId: 'expert-1',
    expertName: 'Alice',
    proposedRate: '1200',
    estimatedDays: '10',
    summary: 'Professional frontend development',
    status: 'pending',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  BuyerProposal(
    id: '2',
    projectId: 'proj-1',
    expertId: 'expert-2',
    expertName: 'Bob',
    proposedRate: '900',
    estimatedDays: '7',
    summary: 'Quick turnaround with great reviews',
    status: 'pending',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
];

class ProposalsListPage extends ConsumerWidget {
  const ProposalsListPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(buyerProposalsProvider);
    final body = proposalsAsync.when(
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
                const Text('Could not load proposals'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (proposals) {
        if (proposals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mail_outline_rounded, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No proposals yet', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Proposals will appear here as experts respond to your projects', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.all(16),
          itemCount: proposals.length,
          itemBuilder: (context, index) {
            final proposal = proposals[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  child: Text(proposal.expertName.characters.first.toUpperCase()),
                ),
                title: Text(proposal.expertName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(proposal.summary),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('\$${proposal.proposedRate}', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(width: 12),
                        Text('${proposal.estimatedDays} days'),
                        const Spacer(),
                        Chip(label: Text(proposal.status)),
                      ],
                    ),
                  ],
                ),
                isThreeLine: true,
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
        title: const Text('Proposals'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(buyerProposalsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }
}
