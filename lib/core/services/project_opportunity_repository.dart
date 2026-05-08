import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/project_opportunity.dart';

class ProjectOpportunityRepository {
  ProjectOpportunityRepository(this.client);

  final SupabaseClient client;

  Future<List<ProjectOpportunity>> listOpportunities({
    required String expertId,
    List<String>? skillFilter,
    String? sortBy = 'created_at',
    int limit = 20,
  }) async {
    var query = client
        .from('project_opportunities')
        .select('id, title, summary, budget_min, budget_max, duration, skills_tags, proposal_count, is_urgent, created_at, buyer_verified');

    if (skillFilter != null && skillFilter.isNotEmpty) {
      query = query.filter('skills_tags', 'cs', '{${skillFilter.join(',')}}');
    }

    final rows = await query
        .order(sortBy ?? 'created_at', ascending: false)
        .limit(limit);

    return (rows as List)
        .map((row) => ProjectOpportunity.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<ProjectOpportunity> getOpportunity({required String opportunityId}) async {
    final row = await client
        .from('project_opportunities')
        .select('id, title, summary, budget_min, budget_max, duration, skills_tags, proposal_count, is_urgent, created_at, buyer_verified')
        .eq('id', opportunityId)
        .single();

    return ProjectOpportunity.fromJson(Map<String, dynamic>.from(row as Map));
  }
}
