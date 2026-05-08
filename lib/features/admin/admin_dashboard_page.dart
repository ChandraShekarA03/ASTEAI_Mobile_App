import 'package:flutter/material.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Platform Overview', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: const [
                _StatCard(label: 'Total Users', value: '1,240', icon: Icons.people_outline_rounded),
                _StatCard(label: 'Active Contracts', value: '85', icon: Icons.description_outlined),
                _StatCard(label: 'Pending Reviews', value: '12', icon: Icons.rate_review_outlined),
                _StatCard(label: 'Daily Revenue', value: '\$4,500', icon: Icons.payments_outlined),
              ],
            ),
            const SizedBox(height: 24),
            Text('Management Tools', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.verified_user_rounded),
              title: const Text('Expert Verifications'),
              trailing: const CircleAvatar(radius: 12, child: Text('5', style: TextStyle(fontSize: 12))),
              onTap: () {
                // Navigate to AdminReviewPage
              },
            ),
            const ListTile(
              leading: Icon(Icons.report_gmailerrorred_rounded),
              title: Text('Reported Content'),
              trailing: CircleAvatar(radius: 12, child: Text('2', style: TextStyle(fontSize: 12))),
            ),
            const ListTile(
              leading: Icon(Icons.gavel_rounded),
              title: Text('Dispute Resolution'),
            ),
            const ListTile(
              leading: Icon(Icons.analytics_outlined),
              title: Text('Full Analytics Report'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
