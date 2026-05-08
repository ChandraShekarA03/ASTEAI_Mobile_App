import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HowItWorksPage extends StatelessWidget {
  const HowItWorksPage({super.key});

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
                    'How It Works',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'A trust-based marketplace where buyers and experts collaborate',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // For Buyers
                  const Text(
                    'For Buyers',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _WorkflowStep(
                    number: '1',
                    title: 'Post a Project',
                    description: 'Describe your work with details, timeline, and budget',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '2',
                    title: 'Receive Proposals',
                    description: 'Expert professionals submit proposals matching your needs',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '3',
                    title: 'Collaborate',
                    description: 'Chat, review portfolios, and select the right expert',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '4',
                    title: 'Execute & Pay',
                    description: 'Sign contracts, fund escrow, and manage milestones',
                  ),
                  const SizedBox(height: 32),
                  // For Experts
                  const Text(
                    'For Experts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _WorkflowStep(
                    number: '1',
                    title: 'Build Your Profile',
                    description: 'Showcase your skills, portfolio, and experience',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '2',
                    title: 'Find Projects',
                    description: 'Browse projects that match your expertise and interests',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '3',
                    title: 'Submit Proposals',
                    description: 'Make compelling pitches with your approach and timeline',
                  ),
                  const SizedBox(height: 12),
                  const _WorkflowStep(
                    number: '4',
                    title: 'Deliver & Earn',
                    description: 'Complete work, get paid, and build your reputation',
                  ),
                  const SizedBox(height: 40),
                  // CTA
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/auth'),
                      child: const Text('Get Started Now'),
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

class _WorkflowStep extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _WorkflowStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFF60A5FA),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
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
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
