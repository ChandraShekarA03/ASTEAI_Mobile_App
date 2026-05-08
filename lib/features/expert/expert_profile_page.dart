import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/app_session.dart';
import '../../core/services/supabase_profile_repository.dart';
import '../session/session_controller.dart';

class ExpertProfilePage extends ConsumerStatefulWidget {
  const ExpertProfilePage({super.key});

  @override
  ConsumerState<ExpertProfilePage> createState() => _ExpertProfilePageState();
}

class _ExpertProfilePageState extends ConsumerState<ExpertProfilePage> {
  final _bioController = TextEditingController();
  final _skillsController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Load existing data if available
  }

  @override
  void dispose() {
    _bioController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _submitForVerification() async {
    setState(() => _isSubmitting = true);
    
    try {
      final session = ref.read(sessionControllerProvider).valueOrNull;
      if (session?.userId == null) return;

      // Update status to pendingApproval if not already
      await SupabaseProfileRepository(Supabase.instance.client).updateProfileStatus(
        userId: session!.userId!,
        status: 'pendingApproval',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification request submitted.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expert Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person_rounded, size: 50),
            ),
            const SizedBox(height: 16),
            Text(
              'Expert ${session?.userId?.substring(0, 8)}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            _buildStatusCard(session),
            const SizedBox(height: 24),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                labelText: 'Bio',
                hintText: 'Tell buyers about your expertise...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _skillsController,
              decoration: const InputDecoration(
                labelText: 'Skills (comma separated)',
                hintText: 'AI, Flutter, Python...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submitForVerification,
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text('Request Verification'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(AppSession? session) {
    Color color;
    IconData icon;
    String text;

    if (session?.isVerified ?? false) {
      color = Colors.green;
      icon = Icons.verified_rounded;
      text = 'Verified Expert';
    } else if (session?.status == AccountStatus.pendingApproval) {
      color = Colors.orange;
      icon = Icons.hourglass_empty_rounded;
      text = 'Verification Pending';
    } else {
      color = Colors.grey;
      icon = Icons.info_outline_rounded;
      text = 'Not Verified';
    }

    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
