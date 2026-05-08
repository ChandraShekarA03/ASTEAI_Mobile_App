import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/buyer_contract.dart';
import '../models/app_milestone.dart';

class BuyerContractRepository {
  BuyerContractRepository(this.client);

  final SupabaseClient client;

  Future<List<BuyerContract>> listContracts({required String userId, required bool isExpert}) async {
    var query = client.from('buyer_contracts').select();
    
    if (isExpert) {
      query = query.eq('expert_id', userId);
    } else {
      query = query.eq('owner_id', userId);
    }

    final rows = await query.order('created_at', ascending: false);
    return (rows as List).map((row) => BuyerContract.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> createContract({
    required String projectId,
    required String ownerId,
    required String expertId,
    required String expertName,
    required String title,
    required String totalValue,
    required String depositRequired,
    required DateTime startDate,
    required DateTime endDate,
    String? description,
  }) async {
    await client.from('buyer_contracts').insert({
      'project_id': projectId,
      'owner_id': ownerId,
      'expert_id': expertId,
      'expert_name': expertName,
      'title': title,
      'status': 'active',
      'total_value': totalValue,
      'deposit_required': depositRequired,
      'deposit_funded': '0',
      'milestones': 1,
      'milestones_completed': 0,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'description': description,
    });
  }

  Future<List<AppMilestone>> listMilestones({required String contractId}) async {
    final rows = await client
        .from('milestones')
        .select()
        .eq('contract_id', contractId)
        .order('due_date', ascending: true);

    return (rows as List).map((row) => AppMilestone.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> updateMilestoneStatus({
    required String milestoneId,
    required String status,
  }) async {
    await client.from('milestones').update({
      'status': status,
      if (status == 'completed') 'completed_at': DateTime.now().toIso8601String(),
    }).eq('id', milestoneId);
  }
}
