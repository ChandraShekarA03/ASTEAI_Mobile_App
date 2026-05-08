import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_session.dart';
import '../session/session_controller.dart';

class AccountBlockedPage extends ConsumerWidget {
  const AccountBlockedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
    final reason = switch (session.status) {
      AccountStatus.suspended => 'Your account is suspended. Access is paused until review is complete.',
      AccountStatus.banned => 'Your account is banned. Access to workspaces is blocked.',
      AccountStatus.deleted => 'This account has been deleted. Please register again to continue.',
      _ => 'Access is currently restricted.',
    };

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock_rounded, size: 40),
                    const SizedBox(height: 16),
                    Text('Account access blocked', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    Text(reason),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton(
                          onPressed: () async {
                            await ref.read(sessionControllerProvider.notifier).signOut();
                            if (context.mounted) {
                              context.go('/');
                            }
                          },
                          child: const Text('Return home'),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/auth'),
                          child: const Text('Go to auth'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
