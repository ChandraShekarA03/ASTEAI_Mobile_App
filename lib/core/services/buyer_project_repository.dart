import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/buyer_project.dart';

class BuyerProjectRepository {
  BuyerProjectRepository(this.client);

  final SupabaseClient client;

  Future<List<BuyerProject>> listProjects({required String ownerId}) async {
    final rows = await client
        .from('buyer_projects')
        .select('id, owner_id, title, summary, status, budget_min, budget_max, proposal_count, updated_at')
        .eq('owner_id', ownerId)
        .order('updated_at', ascending: false);

    return rows
        .map((row) => BuyerProject.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<void> createProject({
    required String ownerId,
    required String title,
    required String summary,
    required double budgetMin,
    required double budgetMax,
  }) async {
    await client.from('buyer_projects').insert({
      'owner_id': ownerId,
      'title': title,
      'summary': summary,
      'budget_min': budgetMin,
      'budget_max': budgetMax,
      'status': 'open',
    });
  }
}