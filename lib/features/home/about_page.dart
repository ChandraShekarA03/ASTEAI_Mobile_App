import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/'),
                        child: const Text(
                          'ASTEAI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => context.go('/'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'About ASTEAI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Building the trust-based marketplace of the future',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Our Mission
                  const Text(
                    'Our Mission',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ASTEAI is a trust-based marketplace workflow engine that connects skilled professionals with clients who need their expertise. We believe great work comes from clear communication, transparent processes, and reliable platforms.',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Our Values
                  const Text(
                    'Our Values',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _ValueCard(
                    icon: Icons.shield,
                    title: 'Trust & Safety',
                    description: 'We prioritize secure transactions and verified professionals to build lasting relationships.',
                  ),
                  const SizedBox(height: 12),
                  const _ValueCard(
                    icon: Icons.trending_up,
                    title: 'Growth',
                    description: 'We invest in tools and features that help professionals and clients grow their impact.',
                  ),
                  const SizedBox(height: 12),
                  const _ValueCard(
                    icon: Icons.handshake,
                    title: 'Partnership',
                    description: 'Success means mutual benefit. We partner with our users to solve real problems.',
                  ),
                  const SizedBox(height: 12),
                  const _ValueCard(
                    icon: Icons.auto_awesome,
                    title: 'Innovation',
                    description: 'We leverage modern technology to simplify complex workflows and workflows.',
                  ),
                  const SizedBox(height: 32),
                  // What We Do
                  const Text(
                    'What We Do',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ASTEAI provides:',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BulletPoint('A platform for buyers to post projects and find qualified professionals'),
                        _BulletPoint('A workspace for experts to showcase their skills and earn meaningful income'),
                        _BulletPoint('Admin tools for governance, verification, and dispute resolution'),
                        _BulletPoint('Real-time collaboration features for seamless communication'),
                        _BulletPoint('Secure payment infrastructure with escrow and milestone tracking'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  // CTA
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/auth'),
                      child: const Text('Join Us Today'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF17233E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF60A5FA), size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;

  const _BulletPoint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(
              color: Color(0xFF60A5FA),
              fontSize: 18,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFFD3DBEA),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
