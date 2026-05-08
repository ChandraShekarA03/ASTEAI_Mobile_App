class BuyerProposal {
  const BuyerProposal({
    required this.id,
    required this.projectId,
    required this.expertId,
    required this.expertName,
    required this.proposedRate,
    required this.estimatedDays,
    required this.summary,
    required this.status,
    required this.createdAt,
    this.attachmentUrl,
  });

  final String id;
  final String projectId;
  final String expertId;
  final String expertName;
  final String proposedRate;
  final String estimatedDays;
  final String summary;
  final String status; // pending, accepted, rejected, withdrawn
  final DateTime createdAt;
  final String? attachmentUrl;

  factory BuyerProposal.fromJson(Map<String, dynamic> json) {
    return BuyerProposal(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      expertId: json['expert_id'] as String,
      expertName: json['expert_name'] as String? ?? 'Unknown',
      proposedRate: json['proposed_rate'] as String? ?? '0',
      estimatedDays: json['estimated_days'] as String? ?? '0',
      summary: json['summary'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      attachmentUrl: json['attachment_url'] as String?,
    );
  }
}
