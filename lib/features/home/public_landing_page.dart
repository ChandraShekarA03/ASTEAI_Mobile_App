import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/app_session.dart';
import '../session/session_controller.dart';

class PublicLandingPage extends ConsumerWidget {
  const PublicLandingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).valueOrNull ?? const AppSession.anonymous();
    final hasResumeTarget = session.lastRoute != '/' && session.lastRoute.isNotEmpty;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B1020), Color(0xFF121B33), Color(0xFF09101A)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const Text(
                  'ASTEAI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Trust-based marketplace workflow engine.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Buyers post work, experts deliver, admins govern, and Supabase keeps the shared state in sync.',
                  style: TextStyle(
                    color: Color(0xFFD3DBEA),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                if (hasResumeTarget) ...[
                  Card(
                    color: const Color(0xFF17233E),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Continue where you left off',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your last route was ${session.lastRoute}. Sign in and the app will return you there if your role can access it.',
                            style: const TextStyle(color: Color(0xFFD3DBEA), height: 1.4),
                          ),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: () => context.go('/auth?next=${Uri.encodeComponent(session.lastRoute)}'),
                            child: const Text('Resume'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: () => context.go('/auth'),
                      child: const Text('Continue'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/how-it-works'),
                      child: const Text('Explore platform'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Public entry, role routing, and account-state gating are built into the app shell.',
                  style: TextStyle(color: Color(0xFF9BA8C1)),
                ),
                const SizedBox(height: 32),
                const Divider(color: Color(0xFF384860)),
                const SizedBox(height: 20),
                // Footer Links
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Learn More',
                      style: TextStyle(
                        color: Color(0xFF9BA8C1),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        _FooterLink(
                          label: 'Pricing',
                          onTap: () => context.go('/pricing'),
                        ),
                        _FooterLink(
                          label: 'About',
                          onTap: () => context.go('/about'),
                        ),
                        _FooterLink(
                          label: 'Blog',
                          onTap: () => context.go('/blog'),
                        ),
                        _FooterLink(
                          label: 'Careers',
                          onTap: () => context.go('/careers'),
                        ),
                        _FooterLink(
                          label: 'Contact',
                          onTap: () => context.go('/contact'),
                        ),
                        _FooterLink(
                          label: 'Legal',
                          onTap: () => context.go('/legal'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF60A5FA),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
