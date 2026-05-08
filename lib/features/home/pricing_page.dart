import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PricingPage extends StatelessWidget {
  const PricingPage({super.key});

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
                    'Transparent Pricing',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose a plan that works for your workflow',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Pricing cards
                  const _PricingCard(
                    title: 'Buyer Plan',
                    price: 'Free',
                    description: 'Post projects and manage your workflow',
                    features: [
                      'Unlimited project postings',
                      'Expert discovery',
                      'Messaging and collaboration',
                      'Contract management',
                      'Payment processing',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _PricingCard(
                    title: 'Expert Plan',
                    price: 'Free',
                    description: 'Build your client base and earn',
                    features: [
                      'Profile showcase',
                      'Project browsing',
                      'Proposal submission',
                      'Client messaging',
                      'Earnings dashboard',
                      'Reputation system',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _PricingCard(
                    title: 'Premium Features',
                    price: 'Variable',
                    description: 'Optional add-ons for enhanced visibility',
                    features: [
                      'Featured profile placement',
                      'Priority support',
                      'Advanced analytics',
                      'White-label options',
                      'Team workspace',
                      'API access',
                    ],
                  ),
                  const SizedBox(height: 40),
                  // CTA
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/auth'),
                      child: const Text('Get Started'),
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

class _PricingCard extends StatelessWidget {
  final String title;
  final String price;
  final String description;
  final List<String> features;

  const _PricingCard({
    required this.title,
    required this.price,
    required this.description,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF17233E),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: const TextStyle(
                color: Color(0xFF60A5FA),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                color: Color(0xFFD3DBEA),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            ...features.map((feature) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check, color: Color(0xFF60A5FA), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        feature,
                        style: const TextStyle(
                          color: Color(0xFFD3DBEA),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
