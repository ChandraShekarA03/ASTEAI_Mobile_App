import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/buyer_proposal.dart';

class BuyerProposalRepository {
  BuyerProposalRepository(this.client);

  final SupabaseClient client;

  Future<List<BuyerProposal>> listProposalsForOwner({required String ownerId}) async {
    // Assumes a buyer_proposals view/table that includes owner_id
    final rows = await client
        .from('buyer_proposals')
        .select('id, project_id, expert_id, expert_name, proposed_rate, estimated_days, summary, status, created_at, attachment_url')
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return (rows as List).map((row) => BuyerProposal.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<List<BuyerProposal>> listProposalsForProject({required String projectId}) async {
    final rows = await client
        .from('buyer_proposals')
        .select('id, project_id, owner_id, expert_id, expert_name, proposed_rate, estimated_days, summary, status, created_at, attachment_url')
        .eq('project_id', projectId)
        .order('created_at', ascending: false);

    return (rows as List).map((row) => BuyerProposal.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<List<BuyerProposal>> listProposalsForExpert({required String expertId}) async {
    final rows = await client
        .from('buyer_proposals')
        .select('id, project_id, expert_id, expert_name, proposed_rate, estimated_days, summary, status, created_at, attachment_url')
        .eq('expert_id', expertId)
        .order('created_at', ascending: false);

    return (rows as List).map((row) => BuyerProposal.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> submitProposal({
    required String ownerId,
    required String projectId,
    required String expertId,
    required String expertName,
    required String proposedRate,
    required String estimatedDays,
    required String summary,
  }) async {
    await client.from('buyer_proposals').insert({
      'owner_id': ownerId,
      'project_id': projectId,
      'expert_id': expertId,
      'expert_name': expertName,
      'proposed_rate': proposedRate,
      'estimated_days': estimatedDays,
      'summary': summary,
      'status': 'pending',
    });
  }

  Future<void> updateProposalStatus({
    required String proposalId,
    required String status,
  }) async {
    await client.from('buyer_proposals').update({
      'status': status,
    }).eq('id', proposalId);
  }
}

