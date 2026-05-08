import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/buyer_proposal.dart';
import '../../core/models/user_role.dart';
import '../../core/services/buyer_proposal_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final expertProposalsProvider = FutureProvider.autoDispose<List<BuyerProposal>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null || !SupabaseBootstrap.isConfigured) {
    return _demoExpertProposals();
  }

  return BuyerProposalRepository(Supabase.instance.client).listProposalsForExpert(expertId: session.userId!);
});

List<BuyerProposal> _demoExpertProposals() => [
  BuyerProposal(
    id: 'demo-1',
    projectId: 'proj-11',
    expertId: 'expert-demo',
    expertName: 'You',
    proposedRate: '1800',
    estimatedDays: '12',
    summary: 'Mobile redesign with QA handoff included.',
    status: 'pending',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
];

class ExpertProposalsPage extends ConsumerWidget {
  const ExpertProposalsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(expertProposalsProvider);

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
                const Text('Could not load expert proposals'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (proposals) {
        if (proposals.isEmpty) {
          return const ListTile(
            leading: Icon(Icons.description_outlined),
            title: Text('No proposals submitted yet'),
            subtitle: Text('Use the Add Proposal action to submit your first proposal.'),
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
                title: Text('Project ${proposal.projectId}'),
                subtitle: Text('${proposal.summary}\n${proposal.estimatedDays} days • \$${proposal.proposedRate}'),
                isThreeLine: true,
                trailing: Chip(label: Text(proposal.status)),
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
        title: const Text('My Proposals'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertProposalsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSubmitProposalDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Submit proposal'),
      ),
    );
  }

  Future<void> _showSubmitProposalDialog(BuildContext context, WidgetRef ref) async {
    final ownerIdController = TextEditingController();
    final projectIdController = TextEditingController();
    final rateController = TextEditingController();
    final daysController = TextEditingController();
    final summaryController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Proposal'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: ownerIdController, decoration: const InputDecoration(labelText: 'Buyer owner ID')),
              TextField(controller: projectIdController, decoration: const InputDecoration(labelText: 'Project ID')),
              TextField(controller: rateController, decoration: const InputDecoration(labelText: 'Proposed rate (USD)')),
              TextField(controller: daysController, decoration: const InputDecoration(labelText: 'Estimated days')),
              TextField(controller: summaryController, decoration: const InputDecoration(labelText: 'Summary'), minLines: 2, maxLines: 4),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final session = ref.read(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
              if (session.userId == null || !SupabaseBootstrap.isConfigured) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sign in and configure Supabase to submit proposals.')),
                  );
                }
                return;
              }

              await BuyerProposalRepository(Supabase.instance.client).submitProposal(
                ownerId: ownerIdController.text.trim(),
                projectId: projectIdController.text.trim(),
                expertId: session.userId!,
                expertName: session.role.label,
                proposedRate: rateController.text.trim(),
                estimatedDays: daysController.text.trim(),
                summary: summaryController.text.trim(),
              );

              if (context.mounted) {
                Navigator.of(context).pop();
                ref.invalidate(expertProposalsProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Proposal submitted.')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    ownerIdController.dispose();
    projectIdController.dispose();
    rateController.dispose();
    daysController.dispose();
    summaryController.dispose();
  }
}
