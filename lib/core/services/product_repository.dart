import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_product.dart';

class ProductRepository {
  ProductRepository(this.client);

  final SupabaseClient client;

  Future<List<AppProduct>> listProducts({String? expertId, String? category, int limit = 20}) async {
    var query = client.from('products').select();
    
    if (expertId != null) {
      query = query.eq('expert_id', expertId);
    }
    if (category != null) {
      query = query.eq('category', category);
    }

    final rows = await query.order('created_at', ascending: false).limit(limit);
    return (rows as List).map((row) => AppProduct.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<void> createProduct({
    required String expertId,
    required String title,
    required String description,
    required double price,
    required String category,
    required String downloadUrl,
  }) async {
    await client.from('products').insert({
      'expert_id': expertId,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'download_url': downloadUrl,
    });
  }
}
