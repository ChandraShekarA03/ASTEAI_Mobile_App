import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CareersPage extends StatelessWidget {
  const CareersPage({super.key});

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
                    'Careers at ASTEAI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Join our team and help build the future of trusted marketplaces',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Culture
                  const Text(
                    'Why Work With Us',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'We\'re building a marketplace that connects talented professionals with meaningful opportunities. Our team is passionate about creating trust-based systems that empower both buyers and experts.',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Benefits
                  const _BenefitCard(
                    icon: Icons.trending_up,
                    title: 'Growth Opportunity',
                    description: 'Work on challenging problems that impact millions of users.',
                  ),
                  const SizedBox(height: 12),
                  const _BenefitCard(
                    icon: Icons.people,
                    title: 'Great Team',
                    description: 'Collaborate with talented and passionate professionals.',
                  ),
                  const SizedBox(height: 12),
                  const _BenefitCard(
                    icon: Icons.public,
                    title: 'Global Impact',
                    description: 'Help create a more connected and fair global marketplace.',
                  ),
                  const SizedBox(height: 12),
                  const _BenefitCard(
                    icon: Icons.auto_awesome,
                    title: 'Innovation Culture',
                    description: 'We encourage experimentation and creative problem-solving.',
                  ),
                  const SizedBox(height: 32),
                  // Open Positions
                  const Text(
                    'Open Positions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _JobCard(
                    title: 'Senior Flutter Engineer',
                    department: 'Engineering',
                    location: 'Remote',
                  ),
                  const SizedBox(height: 12),
                  const _JobCard(
                    title: 'Backend Engineer',
                    department: 'Engineering',
                    location: 'Remote',
                  ),
                  const SizedBox(height: 12),
                  const _JobCard(
                    title: 'Product Manager',
                    department: 'Product',
                    location: 'Remote',
                  ),
                  const SizedBox(height: 12),
                  const _JobCard(
                    title: 'Marketing Manager',
                    department: 'Marketing',
                    location: 'Remote',
                  ),
                  const SizedBox(height: 32),
                  // CTA
                  const Text(
                    'Don\'t see a role that fits? Send us your resume and let\'s talk about creating a position that leverages your unique skills.',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/contact'),
                      child: const Text('Get in Touch'),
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

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _BenefitCard({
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

class _JobCard extends StatelessWidget {
  final String title;
  final String department;
  final String location;

  const _JobCard({
    required this.title,
    required this.department,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF17233E),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.work_outline, color: Color(0xFF60A5FA), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      department,
                      style: const TextStyle(
                        color: Color(0xFFD3DBEA),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: Color(0xFF60A5FA), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: const TextStyle(
                        color: Color(0xFFD3DBEA),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
