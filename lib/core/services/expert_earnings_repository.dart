import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/expert_earnings_profile.dart';

class ExpertEarningsRepository {
  ExpertEarningsRepository(this.client);

  final SupabaseClient client;

  Future<ExpertEarningsProfile> getProfile({required String expertId}) async {
    final row = await client
        .from('expert_earnings_profiles')
        .select('expert_id, total_earned, total_paid_out, pending_payout, this_month_earnings, total_proposals_sent, total_contracts_completed, rating, rank, response_time')
        .eq('expert_id', expertId)
        .single();

    return ExpertEarningsProfile.fromJson(Map<String, dynamic>.from(row as Map));
  }
}
