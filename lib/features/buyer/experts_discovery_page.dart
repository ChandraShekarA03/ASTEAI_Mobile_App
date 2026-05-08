import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/services/supabase_profile_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final expertsProvider = FutureProvider.autoDispose<List<AppSession>>((ref) async {
  if (!SupabaseBootstrap.isConfigured) return _demoExperts();
  return SupabaseProfileRepository(Supabase.instance.client).listExperts();
});

List<AppSession> _demoExperts() => [
  const AppSession(
    userId: 'expert-1',
    role: UserRole.expert,
    status: AccountStatus.active,
    isVerified: true,
    languageCode: 'en',
    currencyCode: 'USD',
    lastRoute: '/expert',
    hasCompletedOnboarding: true,
  ),
  const AppSession(
    userId: 'expert-2',
    role: UserRole.expert,
    status: AccountStatus.active,
    isVerified: false,
    languageCode: 'en',
    currencyCode: 'USD',
    lastRoute: '/expert',
    hasCompletedOnboarding: true,
  ),
];

class ExpertsDiscoveryPage extends ConsumerWidget {
  const ExpertsDiscoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expertsAsync = ref.watch(expertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Experts'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(expertsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: expertsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (experts) {
          if (experts.isEmpty) {
            return const Center(child: Text('No experts found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: experts.length,
            itemBuilder: (context, index) {
              final expert = experts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(expert.userId?.characters.first.toUpperCase() ?? 'E'),
                  ),
                  title: Text('Expert ${expert.userId?.substring(0, 5)}'),
                  subtitle: Text(expert.isVerified ? 'Verified Expert' : 'Expert'),
                  trailing: expert.isVerified 
                      ? const Icon(Icons.verified_rounded, color: Colors.green) 
                      : null,
                  onTap: () {
                    // TODO: Navigate to expert profile
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
