class WalletBalance {
  const WalletBalance({
    required this.escrowBalance,
    required this.availableBalance,
    required this.totalEarned,
    required this.currency,
  });

  final double escrowBalance;
  final double availableBalance;
  final double totalEarned;
  final String currency;

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    double parseMoney(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return WalletBalance(
      escrowBalance: parseMoney(json['escrow_balance']),
      availableBalance: parseMoney(json['available_balance']),
      totalEarned: parseMoney(json['total_earned']),
      currency: json['currency'] as String? ?? 'USD',
    );
  }
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type, // income, expense, escrow_hold, escrow_release
    required this.amount,
    required this.description,
    required this.contractId,
    required this.createdAt,
  });

  final String id;
  final String type;
  final double amount;
  final String description;
  final String? contractId;
  final DateTime createdAt;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    double parseMoney(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return WalletTransaction(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: parseMoney(json['amount']),
      description: json['description'] as String? ?? '',
      contractId: json['contract_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
