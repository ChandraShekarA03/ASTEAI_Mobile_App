import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../session/session_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingStep> _steps = [
    const _OnboardingStep(
      title: 'Welcome to ASTEAI',
      description: 'The marketplace where experts and businesses connect using AI-assisted matching.',
      icon: Icons.auto_awesome_rounded,
    ),
    const _OnboardingStep(
      title: 'Post Projects',
      description: 'As a buyer, you can post projects and receive proposals from verified experts.',
      icon: Icons.work_outline_rounded,
    ),
    const _OnboardingStep(
      title: 'Offer Services',
      description: 'As an expert, you can list your services and digital products for sale.',
      icon: Icons.storefront_rounded,
    ),
    const _OnboardingStep(
      title: 'Secure Payments',
      description: 'Our escrow system ensures that experts are paid and buyers get what they paid for.',
      icon: Icons.account_balance_wallet_outlined,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onFinish() {
    ref.read(sessionControllerProvider.notifier).updatePreferences(); // This marks onboarding as completed if we update logic
    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemCount: _steps.length,
                itemBuilder: (context, idx) {
                  final step = _steps[idx];
                  return Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(step.icon, size: 100, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 40),
                        Text(
                          step.title,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          step.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _onFinish,
                    child: const Text('Skip'),
                  ),
                  Row(
                    children: List.generate(_steps.length, (idx) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPage == idx 
                              ? Theme.of(context).colorScheme.primary 
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                      );
                    }),
                  ),
                  IconButton.filled(
                    onPressed: () {
                      if (_currentPage < _steps.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _onFinish();
                      }
                    },
                    icon: Icon(_currentPage < _steps.length - 1 ? Icons.chevron_right_rounded : Icons.check_rounded),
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

class _OnboardingStep {
  const _OnboardingStep({required this.title, required this.description, required this.icon});
  final String title;
  final String description;
  final IconData icon;
}
