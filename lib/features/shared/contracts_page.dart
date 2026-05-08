import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/buyer_contract.dart';
import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/services/buyer_contract_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';
import 'contract_detail_page.dart';

final userContractsProvider = FutureProvider.autoDispose<List<BuyerContract>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
  if (session.userId == null) return _demoContracts();
  if (!SupabaseBootstrap.isConfigured) return _demoContracts();
  
  return BuyerContractRepository(Supabase.instance.client).listContracts(
    userId: session.userId!,
    isExpert: session.role == UserRole.expert,
  );
});

List<BuyerContract> _demoContracts() => [
  BuyerContract(
    id: 'c1',
    projectId: 'p1',
    expertId: 'e1',
    expertName: 'Sarah K.',
    title: 'Mobile App Redesign',
    status: 'active',
    totalValue: '3000',
    depositRequired: '600',
    depositFunded: '600',
    milestones: 3,
    milestonesCompleted: 1,
    startDate: DateTime.now().subtract(const Duration(days: 10)),
    endDate: DateTime.now().add(const Duration(days: 20)),
    createdAt: DateTime.now().subtract(const Duration(days: 11)),
  ),
];

class ContractsPage extends ConsumerWidget {
  const ContractsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contractsAsync = ref.watch(userContractsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contracts'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(userContractsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: contractsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (contracts) {
          if (contracts.isEmpty) {
            return const Center(child: Text('No contracts found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: contracts.length,
            itemBuilder: (context, index) {
              final contract = contracts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(contract.title),
                  subtitle: Text('${contract.expertName} • \$${contract.totalValue}'),
                  trailing: Text(contract.status.toUpperCase(), style: const TextStyle(fontSize: 10)),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ContractDetailPage(contract: contract),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
