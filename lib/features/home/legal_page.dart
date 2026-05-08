import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LegalPage extends StatefulWidget {
  const LegalPage({super.key});

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  String _selectedPolicy = 'privacy';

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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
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
              ),
              // Policy Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    _PolicyTab(
                      label: 'Privacy',
                      isSelected: _selectedPolicy == 'privacy',
                      onTap: () => setState(() => _selectedPolicy = 'privacy'),
                    ),
                    const SizedBox(width: 8),
                    _PolicyTab(
                      label: 'Terms',
                      isSelected: _selectedPolicy == 'terms',
                      onTap: () => setState(() => _selectedPolicy = 'terms'),
                    ),
                    const SizedBox(width: 8),
                    _PolicyTab(
                      label: 'Cookies',
                      isSelected: _selectedPolicy == 'cookies',
                      onTap: () => setState(() => _selectedPolicy = 'cookies'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildPolicyContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyContent() {
    if (_selectedPolicy == 'privacy') {
      return const _PrivacyPolicy();
    } else if (_selectedPolicy == 'terms') {
      return const _TermsOfService();
    } else {
      return const _CookiePolicy();
    }
  }
}

class _PolicyTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PolicyTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF60A5FA) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF9BA8C1),
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _PrivacyPolicy extends StatelessWidget {
  const _PrivacyPolicy();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Privacy Policy',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Last updated: May 7, 2024',
          style: TextStyle(
            color: Color(0xFF9BA8C1),
            fontSize: 14,
          ),
        ),
        SizedBox(height: 24),
        _PolicySection(
          title: 'Introduction',
          content: 'ASTEAI ("we", "us", "our", or "Company") operates the ASTEAI mobile application. This page informs you of our policies regarding the collection, use, and disclosure of personal data when you use our Service.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Information Collection and Use',
          content: 'We collect several different types of information for various purposes to provide and improve our Service to you.\n\n• Account Information: When you create an account, we collect your name, email address, password, and profile information.\n\n• Payment Information: Payment processing is handled by our payment partners.\n\n• Usage Data: We may collect information about how the Service is accessed and used.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Security of Data',
          content: 'The security of your data is important to us but remember that no method of transmission over the Internet or method of electronic storage is 100% secure. While we strive to use commercially acceptable means to protect your Personal Data, we cannot guarantee its absolute security.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Changes to This Privacy Policy',
          content: 'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "effective date" at the top of this Privacy Policy.',
        ),
        SizedBox(height: 40),
      ],
    );
  }
}

class _TermsOfService extends StatelessWidget {
  const _TermsOfService();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Terms of Service',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Last updated: May 7, 2024',
          style: TextStyle(
            color: Color(0xFF9BA8C1),
            fontSize: 14,
          ),
        ),
        SizedBox(height: 24),
        _PolicySection(
          title: 'Acceptance of Terms',
          content: 'By accessing and using the ASTEAI service, you accept and agree to be bound by the terms and provision of this agreement.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Use License',
          content: 'Permission is granted to temporarily download one copy of the materials (information or software) on ASTEAI\'s mobile application for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:\n\n• Modify or copy the materials\n• Use the materials for any commercial purpose or for any public display\n• Attempt to decompile or reverse engineer any software contained on ASTEAI\n• Remove any copyright or other proprietary notations from the materials',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Disclaimer',
          content: 'The materials on ASTEAI\'s mobile application are provided on an "as is" basis. ASTEAI makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Limitations',
          content: 'In no event shall ASTEAI or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use the materials on ASTEAI\'s mobile application.',
        ),
        SizedBox(height: 40),
      ],
    );
  }
}

class _CookiePolicy extends StatelessWidget {
  const _CookiePolicy();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cookie Policy',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Last updated: May 7, 2024',
          style: TextStyle(
            color: Color(0xFF9BA8C1),
            fontSize: 14,
          ),
        ),
        SizedBox(height: 24),
        _PolicySection(
          title: 'What Are Cookies',
          content: 'Cookies are small pieces of text sent to your web browser by a website you visit. Cookies are used to store information about your preferences and to tailor a website to your interests.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'How We Use Cookies',
          content: 'We use cookies to understand and save your preferences for future visits and compile aggregate data about site traffic and site interaction so that we can offer better site experiences and tools in the future.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Types of Cookies',
          content: 'We use the following types of cookies:\n\n• Session Cookies: Temporary cookies that expire when you close your browser.\n\n• Persistent Cookies: Remain on your device until they expire or you delete them.\n\n• Third-Party Cookies: Set by third-party services we use to improve the application.',
        ),
        SizedBox(height: 16),
        _PolicySection(
          title: 'Controlling Cookies',
          content: 'You can control and/or delete cookies as you wish. If you delete cookies, you may not be able to use some or all features of the ASTEAI service. Most web browsers allow you to refuse cookies or alert you when cookies are being sent.',
        ),
        SizedBox(height: 40),
      ],
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            color: Color(0xFFD3DBEA),
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
