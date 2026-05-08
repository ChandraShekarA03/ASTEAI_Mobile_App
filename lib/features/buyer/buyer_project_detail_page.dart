import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/buyer_project.dart';
import '../../core/models/buyer_proposal.dart';
import '../../core/services/buyer_proposal_repository.dart';
import '../../core/services/buyer_contract_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final projectProposalsProvider = FutureProvider.family.autoDispose<List<BuyerProposal>, String>((ref, projectId) async {
  if (!SupabaseBootstrap.isConfigured) return [];
  return BuyerProposalRepository(Supabase.instance.client).listProposalsForProject(projectId: projectId);
});

class BuyerProjectDetailPage extends ConsumerWidget {
  const BuyerProjectDetailPage({super.key, required this.project});

  final BuyerProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(projectProposalsProvider(project.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Summary', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(project.summary),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.payments_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text('Budget: \$${project.budgetMin.toStringAsFixed(0)} - \$${project.budgetMax.toStringAsFixed(0)}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 20),
                        const SizedBox(width: 8),
                        Text('Status: ${project.status.toUpperCase()}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Proposals', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            proposalsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading proposals: $err'),
              data: (proposals) {
                if (proposals.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text('No proposals yet.'),
                    ),
                  );
                }

                return Column(
                  children: proposals.map((proposal) => _ProposalCard(proposal: proposal, project: project)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProposalCard extends ConsumerWidget {
  const _ProposalCard({required this.proposal, required this.project});

  final BuyerProposal proposal;
  final BuyerProject project;

  Future<void> _handleAccept(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Proposal?'),
        content: Text('This will create a contract with ${proposal.expertName} for \$${proposal.proposedRate}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Accept')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final client = Supabase.instance.client;
      // 1. Update proposal status
      await BuyerProposalRepository(client).updateProposalStatus(
        proposalId: proposal.id,
        status: 'accepted',
      );

      // 2. Create contract
      await BuyerContractRepository(client).createContract(
        projectId: project.id,
        ownerId: project.ownerId,
        expertId: proposal.expertId,
        expertName: proposal.expertName,
        title: project.title,
        totalValue: proposal.proposedRate,
        depositRequired: ((double.tryParse(proposal.proposedRate) ?? 0) * 0.2).toStringAsFixed(2), // 20% deposit
        startDate: DateTime.now(),
        endDate: DateTime.now().add(Duration(days: int.tryParse(proposal.estimatedDays) ?? 7)),
        description: proposal.summary,
      );

      if (context.mounted) {
        ref.invalidate(projectProposalsProvider(project.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proposal accepted and contract created!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    proposal.expertName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '\$${proposal.proposedRate}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(proposal.summary),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 16),
                const SizedBox(width: 4),
                Text('${proposal.estimatedDays} days'),
                const Spacer(),
                if (proposal.status == 'pending') ...[
                  TextButton(
                    onPressed: () {
                      // Handle reject
                    },
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _handleAccept(context, ref),
                    child: const Text('Accept'),
                  ),
                ] else
                  Chip(label: Text(proposal.status.toUpperCase())),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
