class AppProduct {
  const AppProduct({
    required this.id,
    required this.expertId,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.downloadUrl,
    required this.rating,
    required this.reviewCount,
    required this.salesCount,
    required this.createdAt,
  });

  final String id;
  final String expertId;
  final String title;
  final String description;
  final double price;
  final String category;
  final String downloadUrl;
  final double rating;
  final int reviewCount;
  final int salesCount;
  final DateTime createdAt;

  factory AppProduct.fromJson(Map<String, dynamic> json) {
    return AppProduct(
      id: json['id'] as String,
      expertId: json['expert_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? 'General',
      downloadUrl: json['download_url'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      salesCount: (json['sales_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
