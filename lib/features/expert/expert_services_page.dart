import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/models/app_session.dart';
import '../../core/models/expert_service.dart';
import '../../core/services/expert_service_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';

final expertServicesProvider = FutureProvider.autoDispose<List<ExpertService>>((ref) async {
  final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();

  if (session.userId == null) {
    return _demoServices();
  }

  if (!SupabaseBootstrap.isConfigured) {
    return _demoServices();
  }

  return ExpertServiceRepository(Supabase.instance.client).listServices(expertId: session.userId!);
});

List<ExpertService> _demoServices() => [
  const ExpertService(
    id: '1',
    expertId: 'expert-1',
    title: 'Brand sprint',
    description: 'A 5-day intensive design sprint to create a complete brand identity system including logo, color palette, typography, and brand guidelines.',
    basePrice: 2500,
    duration: '5 days',
    deliverables: ['Logo design', 'Color palette', 'Typography system', 'Brand guidelines document'],
    rating: 4.8,
    reviewCount: 24,
    totalOrders: 18,
  ),
  const ExpertService(
    id: '2',
    expertId: 'expert-1',
    title: 'Figma handoff',
    description: 'Complete design system delivery with interactive prototypes and developer handoff documentation.',
    basePrice: 1800,
    duration: '2 weeks',
    deliverables: ['Design system', 'Interactive prototypes', 'Developer documentation', 'Component library'],
    rating: 4.9,
    reviewCount: 31,
    totalOrders: 22,
  ),
  const ExpertService(
    id: '3',
    expertId: 'expert-1',
    title: 'Mobile app UI',
    description: 'Full mobile app user interface design including user flows, wireframes, and high-fidelity mockups.',
    basePrice: 3200,
    duration: '3 weeks',
    deliverables: ['User flows', 'Wireframes', 'High-fidelity designs', 'Asset export'],
    rating: 4.7,
    reviewCount: 19,
    totalOrders: 14,
  ),
];

class ExpertServicesPage extends ConsumerWidget {
  const ExpertServicesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(expertServicesProvider);
    final body = servicesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded),
                const SizedBox(height: 8),
                const Text('Could not load services'),
                const SizedBox(height: 8),
                Text(error.toString(), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
      data: (services) {
        if (services.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.storefront_rounded, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No services published yet', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Create your first service to start offering work', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Navigate to create service
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create service'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: embedded,
          physics: embedded ? const NeverScrollableScrollPhysics() : null,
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  service.description,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(child: Text('Edit')),
                              const PopupMenuItem(child: Text('Delete')),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '\$${service.basePrice.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.schedule_rounded, size: 16, color: Theme.of(context).colorScheme.outline),
                          const SizedBox(width: 4),
                          Text(service.duration, style: Theme.of(context).textTheme.bodySmall),
                          const Spacer(),
                          if (service.rating > 0) ...[
                            const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(service.rating.toStringAsFixed(1), style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(width: 4),
                            Text('(${service.reviewCount})', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('${service.totalOrders} orders', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertServicesProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: () {
              // TODO: Navigate to create/edit service
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: body,
    );
  }
}
