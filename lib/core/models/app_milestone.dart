class AppMilestone {
  const AppMilestone({
    required this.id,
    required this.contractId,
    required this.title,
    required this.description,
    required this.amount,
    required this.status, // pending, funded, in_review, completed, cancelled
    required this.dueDate,
    this.completedAt,
  });

  final String id;
  final String contractId;
  final String title;
  final String description;
  final double amount;
  final String status;
  final DateTime dueDate;
  final DateTime? completedAt;

  factory AppMilestone.fromJson(Map<String, dynamic> json) {
    return AppMilestone(
      id: json['id'] as String,
      contractId: json['contract_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'pending',
      dueDate: DateTime.parse(json['due_date'] as String),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
    );
  }
}
