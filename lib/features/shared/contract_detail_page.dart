import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/buyer_contract.dart';
import '../../core/models/app_milestone.dart';
import '../../core/services/buyer_contract_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final contractMilestonesProvider = FutureProvider.family.autoDispose<List<AppMilestone>, String>((ref, contractId) async {
  if (!SupabaseBootstrap.isConfigured) return _demoMilestones(contractId);
  return BuyerContractRepository(Supabase.instance.client).listMilestones(contractId: contractId);
});

List<AppMilestone> _demoMilestones(String contractId) => [
  AppMilestone(
    id: 'm1',
    contractId: contractId,
    title: 'Initial Research',
    description: 'Market research and competitive analysis.',
    amount: 500,
    status: 'completed',
    dueDate: DateTime.now().subtract(const Duration(days: 5)),
    completedAt: DateTime.now().subtract(const Duration(days: 4)),
  ),
  AppMilestone(
    id: 'm2',
    contractId: contractId,
    title: 'UI Design',
    description: 'High-fidelity mockups for all screens.',
    amount: 1000,
    status: 'funded',
    dueDate: DateTime.now().add(const Duration(days: 2)),
  ),
  AppMilestone(
    id: 'm3',
    contractId: contractId,
    title: 'Frontend Development',
    description: 'React/Next.js implementation.',
    amount: 1500,
    status: 'pending',
    dueDate: DateTime.now().add(const Duration(days: 10)),
  ),
];

class ContractDetailPage extends ConsumerWidget {
  const ContractDetailPage({super.key, required this.contract});

  final BuyerContract contract;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestonesAsync = ref.watch(contractMilestonesProvider(contract.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(contract.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(context),
            const SizedBox(height: 24),
            Text('Milestones', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            milestonesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error: $err'),
              data: (milestones) {
                if (milestones.isEmpty) {
                  return const Text('No milestones defined.');
                }
                return Column(
                  children: milestones.map((m) => _MilestoneCard(milestone: m)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Card(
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
                      Text('Expert', style: Theme.of(context).textTheme.bodySmall),
                      Text(contract.expertName, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                _StatusChip(status: contract.status),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoItem(label: 'Total Value', value: '\$${contract.totalValue}'),
                _InfoItem(label: 'Deposit', value: '\$${contract.depositRequired}'),
                _InfoItem(label: 'Funded', value: '\$${contract.depositFunded}'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoItem(label: 'Start Date', value: '${contract.startDate.month}/${contract.startDate.day}/${contract.startDate.year}'),
                _InfoItem(label: 'End Date', value: '${contract.endDate.month}/${contract.endDate.day}/${contract.endDate.year}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({required this.milestone});

  final AppMilestone milestone;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(milestone.title),
        subtitle: Text('\$${milestone.amount} • Due ${milestone.dueDate.month}/${milestone.dueDate.day}'),
        trailing: _MilestoneStatusIcon(status: milestone.status),
        onTap: () {
          // TODO: Milestone details / action
        },
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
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
      label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 10)),
      backgroundColor: Colors.blue.withValues(alpha: 0.1),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _MilestoneStatusIcon extends StatelessWidget {
  const _MilestoneStatusIcon({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    switch (status) {
      case 'completed':
        return const Icon(Icons.check_circle_rounded, color: Colors.green);
      case 'funded':
        return const Icon(Icons.account_balance_wallet_outlined, color: Colors.blue);
      case 'in_review':
        return const Icon(Icons.rate_review_outlined, color: Colors.orange);
      default:
        return const Icon(Icons.radio_button_unchecked_rounded, color: Colors.grey);
    }
  }
}
