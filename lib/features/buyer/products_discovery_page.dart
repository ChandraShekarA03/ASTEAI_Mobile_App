import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_product.dart';
import '../../core/services/product_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final allProductsProvider = FutureProvider.autoDispose<List<AppProduct>>((ref) async {
  if (!SupabaseBootstrap.isConfigured) return _demoProducts();
  return ProductRepository(Supabase.instance.client).listProducts();
});

List<AppProduct> _demoProducts() => [
  AppProduct(
    id: '1',
    expertId: 'expert-1',
    title: 'AI Prompt Library',
    description: '100+ high-quality prompts for midjourney and GPT-4.',
    price: 29,
    category: 'Templates',
    downloadUrl: 'https://example.com/dl/1',
    rating: 4.8,
    reviewCount: 150,
    salesCount: 500,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  ),
  AppProduct(
    id: '2',
    expertId: 'expert-2',
    title: 'SaaS Design Kit',
    description: 'Complete Figma design system for your next SaaS project.',
    price: 99,
    category: 'Design',
    downloadUrl: 'https://example.com/dl/2',
    rating: 4.9,
    reviewCount: 45,
    salesCount: 120,
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
  ),
];

class ProductsDiscoveryPage extends ConsumerWidget {
  const ProductsDiscoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(allProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Products'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(allProductsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No products found.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    // TODO: Navigate to product detail
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Center(
                          child: Icon(Icons.inventory_2_outlined, size: 48, color: Theme.of(context).colorScheme.outline),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.title,
                              style: Theme.of(context).textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.category,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '\$${product.price.toStringAsFixed(0)}',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                                Text(
                                  product.rating.toString(),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
