import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/wallet.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../../core/services/wallet_repository.dart';
import '../session/session_controller.dart';

final walletBalanceProvider = FutureProvider.autoDispose<WalletBalance>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoBalance();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoBalance();
  }

  return WalletRepository(Supabase.instance.client).getBalance(userId: session.userId!);
});

final walletTransactionsProvider = FutureProvider.autoDispose<List<WalletTransaction>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoTransactions();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoTransactions();
  }

  return WalletRepository(Supabase.instance.client).listTransactions(userId: session.userId!);
});

WalletBalance _demoBalance() => const WalletBalance(
  escrowBalance: 2200,
  availableBalance: 1500,
  totalEarned: 0,
  currency: 'USD',
);

List<WalletTransaction> _demoTransactions() => [
  WalletTransaction(
    id: '1',
    type: 'expense',
    amount: -450,
    description: 'Payment for design contract',
    contractId: 'contract-1',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  WalletTransaction(
    id: '2',
    type: 'escrow_hold',
    amount: -2200,
    description: 'Escrow hold for active contract',
    contractId: 'contract-2',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  WalletTransaction(
    id: '3',
    type: 'expense',
    amount: -1848,
    description: 'Payment for development work',
    contractId: 'contract-3',
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
];

class BuyerWalletPage extends ConsumerWidget {
  const BuyerWalletPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(walletBalanceProvider);
    final transactionsAsync = ref.watch(walletTransactionsProvider);
    final body = SingleChildScrollView(
      physics: embedded ? const NeverScrollableScrollPhysics() : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Cards
            balanceAsync.when(
              loading: () => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline_rounded),
                      const SizedBox(height: 8),
                      const Text('Could not load wallet balance'),
                      const SizedBox(height: 8),
                      Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              data: (balance) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Escrow Balance', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Text(
                            '${balance.currency} ${balance.escrowBalance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Reserved for active contracts',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Available Balance', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Text(
                            '${balance.currency} ${balance.availableBalance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ready to spend',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Transactions Header
            Text('Recent Activity', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            // Transactions List
            transactionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline_rounded),
                      const SizedBox(height: 8),
                      const Text('Could not load transactions'),
                      const SizedBox(height: 8),
                      Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Icon(Icons.history_rounded, size: 48, color: Theme.of(context).colorScheme.outline),
                          const SizedBox(height: 16),
                          Text('No transactions yet', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getTransactionColor(context, transaction.type),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(_getTransactionIcon(transaction.type), color: Colors.white),
                        ),
                        title: Text(transaction.description),
                        subtitle: Text(_formatDate(transaction.createdAt), style: Theme.of(context).textTheme.bodySmall),
                        trailing: Text(
                          '${transaction.amount < 0 ? '-' : '+'}${transaction.amount.abs().toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: transaction.amount < 0 ? Colors.red : Colors.green,
                              ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: [
          IconButton(
            onPressed: () {
              ref.invalidate(walletBalanceProvider);
              ref.invalidate(walletTransactionsProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }

  Color _getTransactionColor(BuildContext context, String type) {
    switch (type) {
      case 'income':
        return Colors.green;
      case 'expense':
        return Colors.orange;
      case 'escrow_hold':
        return Colors.blue;
      case 'escrow_release':
        return Colors.purple;
      default:
        return Theme.of(context).colorScheme.outline;
    }
  }

  IconData _getTransactionIcon(String type) {
    switch (type) {
      case 'income':
        return Icons.add_circle_outline_rounded;
      case 'expense':
        return Icons.remove_circle_outline_rounded;
      case 'escrow_hold':
        return Icons.lock_outline_rounded;
      case 'escrow_release':
        return Icons.lock_open_rounded;
      default:
        return Icons.swap_horiz_rounded;
    }
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }
}
