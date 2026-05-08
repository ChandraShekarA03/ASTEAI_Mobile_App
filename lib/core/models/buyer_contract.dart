class BuyerContract {
  const BuyerContract({
    required this.id,
    required this.projectId,
    required this.expertId,
    required this.expertName,
    required this.title,
    required this.status,
    required this.totalValue,
    required this.depositRequired,
    required this.depositFunded,
    required this.milestones,
    required this.milestonesCompleted,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    this.description,
  });

  final String id;
  final String projectId;
  final String expertId;
  final String expertName;
  final String title;
  final String status; // draft, active, paused, completed, disputed, cancelled
  final String totalValue;
  final String depositRequired;
  final String depositFunded;
  final int milestones;
  final int milestonesCompleted;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final String? description;

  factory BuyerContract.fromJson(Map<String, dynamic> json) {
    return BuyerContract(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      expertId: json['expert_id'] as String,
      expertName: json['expert_name'] as String? ?? 'Unknown',
      title: json['title'] as String? ?? 'Untitled',
      status: json['status'] as String? ?? 'draft',
      totalValue: json['total_value'] as String? ?? '0',
      depositRequired: json['deposit_required'] as String? ?? '0',
      depositFunded: json['deposit_funded'] as String? ?? '0',
      milestones: (json['milestones'] as num?)?.toInt() ?? 0,
      milestonesCompleted: (json['milestones_completed'] as num?)?.toInt() ?? 0,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      description: json['description'] as String?,
    );
  }
}
