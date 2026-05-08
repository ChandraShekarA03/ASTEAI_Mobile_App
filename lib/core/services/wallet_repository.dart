import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wallet.dart';

class WalletRepository {
  WalletRepository(this.client);

  final SupabaseClient client;

  Future<WalletBalance> getBalance({required String userId}) async {
    final row = await client
        .from('wallet_balance')
        .select('escrow_balance, available_balance, total_earned, currency')
        .eq('user_id', userId)
        .single();

    return WalletBalance.fromJson(Map<String, dynamic>.from(row as Map));
  }

  Future<List<WalletTransaction>> listTransactions({required String userId, int limit = 50}) async {
    final rows = await client
        .from('wallet_transactions')
        .select('id, type, amount, description, contract_id, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List)
        .map((row) => WalletTransaction.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }
}
