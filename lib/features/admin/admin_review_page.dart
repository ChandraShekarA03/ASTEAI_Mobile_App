import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../../core/services/supabase_profile_repository.dart';
import '../../core/services/supabase_bootstrap.dart';

final pendingProfilesProvider = FutureProvider.autoDispose<List<AppSession>>((ref) async {
  if (!SupabaseBootstrap.isConfigured) return _demoPending();
  return SupabaseProfileRepository(Supabase.instance.client).listPendingProfiles();
});

List<AppSession> _demoPending() => [
  const AppSession(
    userId: 'user-pending-1',
    role: UserRole.expert,
    status: AccountStatus.pendingApproval,
    isVerified: false,
    languageCode: 'en',
    currencyCode: 'USD',
    lastRoute: '/expert',
    hasCompletedOnboarding: true,
  ),
];

class AdminReviewPage extends ConsumerWidget {
  const AdminReviewPage({super.key});

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, String userId, String status, bool verified) async {
    try {
      await SupabaseProfileRepository(Supabase.instance.client).updateProfileStatus(
        userId: userId,
        status: status,
        isVerified: verified,
      );
      ref.invalidate(pendingProfilesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User $status.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingProfilesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Review Queue'),
      ),
      body: pendingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (users) {
          if (users.isEmpty) {
            return const Center(child: Text('No pending approvals.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('User ${user.userId?.substring(0, 8)}'),
                  subtitle: Text('Role: ${user.role.name.toUpperCase()}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.red),
                        onPressed: () => _updateStatus(context, ref, user.userId!, 'suspended', false),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_rounded, color: Colors.green),
                        onPressed: () => _updateStatus(context, ref, user.userId!, 'active', true),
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
