class ProjectOpportunity {
  const ProjectOpportunity({
    required this.id,
    required this.title,
    required this.summary,
    required this.budgetMin,
    required this.budgetMax,
    required this.duration,
    required this.skillsTags,
    required this.proposalCount,
    required this.isUrgent,
    required this.createdAt,
    required this.buyerVerified,
  });

  final String id;
  final String title;
  final String summary;
  final double budgetMin;
  final double budgetMax;
  final String duration; // e.g., "2-4 weeks", "ongoing"
  final List<String> skillsTags;
  final int proposalCount;
  final bool isUrgent;
  final DateTime createdAt;
  final bool buyerVerified;

  factory ProjectOpportunity.fromJson(Map<String, dynamic> json) {
    double parseMoney(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return ProjectOpportunity(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled',
      summary: json['summary'] as String? ?? '',
      budgetMin: parseMoney(json['budget_min']),
      budgetMax: parseMoney(json['budget_max']),
      duration: json['duration'] as String? ?? 'Not specified',
      skillsTags: List<String>.from(json['skills_tags'] as List? ?? []),
      proposalCount: (json['proposal_count'] as num?)?.toInt() ?? 0,
      isUrgent: json['is_urgent'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      buyerVerified: json['buyer_verified'] as bool? ?? false,
    );
  }
}
