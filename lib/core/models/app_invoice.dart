class AppInvoice {
  const AppInvoice({
    required this.id,
    required this.contractId,
    required this.amount,
    required this.status, // unpaid, paid, cancelled
    required this.dueDate,
    this.paidAt,
  });

  final String id;
  final String contractId;
  final double amount;
  final String status;
  final DateTime dueDate;
  final DateTime? paidAt;

  factory AppInvoice.fromJson(Map<String, dynamic> json) {
    return AppInvoice(
      id: json['id'] as String,
      contractId: json['contract_id'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'unpaid',
      dueDate: DateTime.parse(json['due_date'] as String),
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at'] as String) : null,
    );
  }
}
