import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_product.dart';
import '../../core/models/app_session.dart';
import '../../core/services/product_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final expertProductsProvider = FutureProvider.autoDispose<List<AppProduct>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
  if (session.userId == null) return [];
  if (!SupabaseBootstrap.isConfigured) return [];
  return ProductRepository(Supabase.instance.client).listProducts(expertId: session.userId);
});

class ExpertProductsPage extends ConsumerWidget {
  const ExpertProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(expertProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertProductsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: () {
              // TODO: Navigate to create product
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No products listed.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                child: ListTile(
                  title: Text(p.title),
                  subtitle: Text('\$${p.price} • ${p.salesCount} sales'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
