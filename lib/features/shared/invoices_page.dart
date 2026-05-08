import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_invoice.dart';

class InvoicesPage extends ConsumerWidget {
  const InvoicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Demo data for now
    final List<AppInvoice> invoices = [
      AppInvoice(
        id: 'inv-1',
        contractId: 'c1',
        amount: 500,
        status: 'paid',
        dueDate: DateTime.now().subtract(const Duration(days: 5)),
        paidAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      AppInvoice(
        id: 'inv-2',
        contractId: 'c1',
        amount: 1000,
        status: 'unpaid',
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: invoices.length,
        itemBuilder: (context, index) {
          final inv = invoices[index];
          return Card(
            child: ListTile(
              title: Text('Invoice ${inv.id}'),
              subtitle: Text('Due ${inv.dueDate.month}/${inv.dueDate.day}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$${inv.amount}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(inv.status.toUpperCase(), style: TextStyle(fontSize: 10, color: inv.status == 'paid' ? Colors.green : Colors.orange)),
                ],
              ),
              onTap: () {
                // TODO: View invoice detail
              },
            ),
          );
        },
      ),
    );
  }
}
