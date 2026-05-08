class ExpertService {
  const ExpertService({
    required this.id,
    required this.expertId,
    required this.title,
    required this.description,
    required this.basePrice,
    required this.duration,
    required this.deliverables,
    required this.rating,
    required this.reviewCount,
    required this.totalOrders,
  });

  final String id;
  final String expertId;
  final String title;
  final String description;
  final double basePrice;
  final String duration; // e.g., "5 days", "2 weeks"
  final List<String> deliverables;
  final double rating; // 0-5
  final int reviewCount;
  final int totalOrders;

  factory ExpertService.fromJson(Map<String, dynamic> json) {
    double parsePrice(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        return double.tryParse(value) ?? 0;
      }
      return 0;
    }

    return ExpertService(
      id: json['id'] as String,
      expertId: json['expert_id'] as String,
      title: json['title'] as String? ?? 'Untitled Service',
      description: json['description'] as String? ?? '',
      basePrice: parsePrice(json['base_price']),
      duration: json['duration'] as String? ?? 'Not specified',
      deliverables: List<String>.from(json['deliverables'] as List? ?? []),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
    );
  }
}
