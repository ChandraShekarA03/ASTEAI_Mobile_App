class ExpertEarningsProfile {
  const ExpertEarningsProfile({
    required this.expertId,
    required this.totalEarned,
    required this.totalPaidOut,
    required this.pendingPayout,
    required this.thisMonthEarnings,
    required this.totalProposalsSent,
    required this.totalContractsCompleted,
    required this.rating,
    required this.rank,
    required this.responseTime,
  });

  final String expertId;
  final double totalEarned;
  final double totalPaidOut;
  final double pendingPayout;
  final double thisMonthEarnings;
  final int totalProposalsSent;
  final int totalContractsCompleted;
  final double rating; // 0-5
  final String rank; // e.g., "Top 12%", "Level 2"
  final String responseTime; // e.g., "2 hours", "1 day"

  factory ExpertEarningsProfile.fromJson(Map<String, dynamic> json) {
    double parseMoney(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return ExpertEarningsProfile(
      expertId: json['expert_id'] as String,
      totalEarned: parseMoney(json['total_earned']),
      totalPaidOut: parseMoney(json['total_paid_out']),
      pendingPayout: parseMoney(json['pending_payout']),
      thisMonthEarnings: parseMoney(json['this_month_earnings']),
      totalProposalsSent: (json['total_proposals_sent'] as num?)?.toInt() ?? 0,
      totalContractsCompleted: (json['total_contracts_completed'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      rank: json['rank'] as String? ?? 'Unranked',
      responseTime: json['response_time'] as String? ?? 'Unknown',
    );
  }
}
