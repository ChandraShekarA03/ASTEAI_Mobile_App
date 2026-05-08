import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_session.dart';
import '../../core/models/user_role.dart';
import '../session/session_controller.dart';

class VerificationRequiredPage extends ConsumerWidget {
  const VerificationRequiredPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
    final reason = session.role == UserRole.expert
        ? 'Experts must complete verification before accessing this page.'
        : 'This page is currently locked until your account is approved.';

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
                    const Icon(Icons.verified_user_rounded, size: 40),
                    const SizedBox(height: 16),
                    Text('Verification required', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    Text(reason),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton(
                          onPressed: () => context.go(session.workspaceRoute),
                          child: const Text('Back to workspace'),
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
