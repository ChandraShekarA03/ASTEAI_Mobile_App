import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/project_opportunity.dart';
import '../../core/models/user_role.dart';
import '../../core/services/buyer_proposal_repository.dart';
import '../../core/services/supabase_bootstrap.dart';
import '../session/session_controller.dart';
import 'expert_proposals_page.dart';

class OpportunityDetailPage extends ConsumerStatefulWidget {
  const OpportunityDetailPage({super.key, required this.opportunity});

  final ProjectOpportunity opportunity;

  @override
  ConsumerState<OpportunityDetailPage> createState() => _OpportunityDetailPageState();
}

class _OpportunityDetailPageState extends ConsumerState<OpportunityDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _rateController = TextEditingController();
  final _daysController = TextEditingController();
  final _summaryController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _rateController.dispose();
    _daysController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _submitProposal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final session = ref.read(sessionControllerProvider).valueOrNull;
      if (session?.userId == null) throw Exception('Not authenticated');

      await BuyerProposalRepository(Supabase.instance.client).submitProposal(
        ownerId: 'placeholder-owner-id', // In a real app, this would come from the opportunity's owner_id
        projectId: widget.opportunity.id,
        expertId: session!.userId!,
        expertName: session.role.label,
        proposedRate: _rateController.text.trim(),
        estimatedDays: _daysController.text.trim(),
        summary: _summaryController.text.trim(),
      );

      if (mounted) {
        ref.invalidate(expertProposalsProvider);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proposal submitted successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunity Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.opportunity.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.payments_outlined, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          '\$${widget.opportunity.budgetMin.toStringAsFixed(0)} - \$${widget.opportunity.budgetMax.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(widget.opportunity.duration),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Description', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(widget.opportunity.summary),
                    const SizedBox(height: 16),
                    Text('Required Skills', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: widget.opportunity.skillsTags
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text('Submit Your Proposal', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _rateController,
                          decoration: const InputDecoration(
                            labelText: 'Your Rate (\$)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _daysController,
                          decoration: const InputDecoration(
                            labelText: 'Est. Days',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _summaryController,
                    decoration: const InputDecoration(
                      labelText: 'Proposal Summary',
                      hintText: 'Why are you the best fit?',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submitProposal,
                    icon: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.send_rounded),
                    label: const Text('Submit Proposal'),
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
