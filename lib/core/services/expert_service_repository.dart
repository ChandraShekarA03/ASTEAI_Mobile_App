import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/expert_service.dart';

class ExpertServiceRepository {
  ExpertServiceRepository(this.client);

  final SupabaseClient client;

  Future<List<ExpertService>> listServices({required String expertId}) async {
    final rows = await client
        .from('expert_services')
        .select('id, expert_id, title, description, base_price, duration, deliverables, rating, review_count, total_orders')
        .eq('expert_id', expertId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => ExpertService.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<List<ExpertService>> listAllServices({int limit = 20}) async {
    final rows = await client
        .from('expert_services')
        .select('id, expert_id, title, description, base_price, duration, deliverables, rating, review_count, total_orders')
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List)
        .map((row) => ExpertService.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<ExpertService> getService({required String serviceId}) async {
    final row = await client
        .from('expert_services')
        .select('id, expert_id, title, description, base_price, duration, deliverables, rating, review_count, total_orders')
        .eq('id', serviceId)
        .single();

    return ExpertService.fromJson(Map<String, dynamic>.from(row as Map));
  }
}
