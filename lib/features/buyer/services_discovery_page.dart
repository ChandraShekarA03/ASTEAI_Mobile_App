import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/expert_service.dart';
import '../../core/services/expert_service_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final allServicesProvider = FutureProvider.autoDispose<List<ExpertService>>((ref) async {
  if (!SupabaseBootstrap.isConfigured) return _demoServices();
  return ExpertServiceRepository(Supabase.instance.client).listAllServices();
});

List<ExpertService> _demoServices() => [
  ExpertService(
    id: '1',
    expertId: 'expert-1',
    title: 'Custom AI Model Training',
    description: 'Fine-tune LLMs for your specific business needs.',
    basePrice: 500,
    duration: '1 week',
    deliverables: ['Model Weights', 'API Docs'],
    rating: 4.9,
    reviewCount: 25,
    totalOrders: 100,
  ),
  ExpertService(
    id: '2',
    expertId: 'expert-2',
    title: 'UI/UX Design Audit',
    description: 'Improve your conversion rates with a detailed design review.',
    basePrice: 200,
    duration: '3 days',
    deliverables: ['PDF Report', 'Figma File'],
    rating: 4.7,
    reviewCount: 12,
    totalOrders: 40,
  ),
];

class ServicesDiscoveryPage extends ConsumerWidget {
  const ServicesDiscoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(allServicesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Services'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(allServicesProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: servicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (services) {
          if (services.isEmpty) {
            return const Center(child: Text('No services found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    // TODO: Navigate to service detail
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          service.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'From \$${service.basePrice.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${service.rating} (${service.reviewCount})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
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
