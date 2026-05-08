class BuyerProject {
  const BuyerProject({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.summary,
    required this.status,
    required this.budgetMin,
    required this.budgetMax,
    required this.proposalCount,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String title;
  final String summary;
  final String status;
  final double budgetMin;
  final double budgetMax;
  final int proposalCount;
  final DateTime updatedAt;

  factory BuyerProject.fromJson(Map<String, dynamic> json) {
    double parseMoney(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return BuyerProject(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      title: json['title'] as String? ?? 'Untitled project',
      summary: json['summary'] as String? ?? '',
      status: json['status'] as String? ?? 'draft',
      budgetMin: parseMoney(json['budget_min']),
      budgetMax: parseMoney(json['budget_max']),
      proposalCount: (json['proposal_count'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}