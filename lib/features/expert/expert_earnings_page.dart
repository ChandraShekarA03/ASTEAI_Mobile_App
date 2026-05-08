import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/expert_earnings_profile.dart';
import '../../core/services/expert_earnings_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final expertEarningsProvider = FutureProvider.autoDispose<ExpertEarningsProfile>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoEarnings();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoEarnings();
  }

  return ExpertEarningsRepository(Supabase.instance.client).getProfile(expertId: session.userId!);
});

ExpertEarningsProfile _demoEarnings() => const ExpertEarningsProfile(
  expertId: 'expert-demo',
  totalEarned: 24500,
  totalPaidOut: 23200,
  pendingPayout: 1300,
  thisMonthEarnings: 4820,
  totalProposalsSent: 127,
  totalContractsCompleted: 34,
  rating: 4.8,
  rank: 'Top 12%',
  responseTime: '2 hours',
);

class ExpertEarningsPage extends ConsumerWidget {
  const ExpertEarningsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsAsync = ref.watch(expertEarningsProvider);
    final body = earningsAsync.when(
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
                const Text('Could not load earnings'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (earnings) => SingleChildScrollView(
        physics: embedded ? const NeverScrollableScrollPhysics() : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main earnings cards
              GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _EarningsCard(
                    title: 'This Month',
                    amount: earnings.thisMonthEarnings,
                    color: Colors.green,
                    icon: Icons.trending_up_rounded,
                  ),
                  _EarningsCard(
                    title: 'Pending Payout',
                    amount: earnings.pendingPayout,
                    color: Colors.orange,
                    icon: Icons.schedule_rounded,
                  ),
                  _EarningsCard(
                    title: 'Total Earned',
                    amount: earnings.totalEarned,
                    color: Colors.blue,
                    icon: Icons.wallet_rounded,
                  ),
                  _EarningsCard(
                    title: 'Total Paid Out',
                    amount: earnings.totalPaidOut,
                    color: Colors.purple,
                    icon: Icons.check_circle_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Stats section
              Text('Your Profile', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                                  const SizedBox(width: 4),
                                  Text(
                                    earnings.rating.toStringAsFixed(1),
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Rating', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                earnings.rank,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.purple),
                              ),
                              const SizedBox(height: 4),
                              Text('Rank', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                earnings.totalProposalsSent.toString(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text('Proposals sent', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                earnings.totalContractsCompleted.toString(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text('Contracts completed', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Average response time', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 4),
                              Text(
                                earnings.responseTime,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Action buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Navigate to payout settings
                  },
                  child: const Text('Request payout'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: Navigate to earnings history
                  },
                  child: const Text('View detailed earnings history'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertEarningsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _EarningsCard extends StatelessWidget {
  const _EarningsCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String title;
  final double amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$${amount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
