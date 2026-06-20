import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import 'package:intl/intl.dart';
import '../../core/database/app_database.dart';

class AdvancesScreen extends StatefulWidget {
  final Worker worker;

  const AdvancesScreen({super.key, required this.worker});

  @override
  State<AdvancesScreen> createState() => _AdvancesScreenState();
}

class _AdvancesScreenState extends State<AdvancesScreen> {
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  void _showAddAdvanceDialog(BuildContext context, AppDatabase db) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Advance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)', prefixText: '₹'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(labelText: 'Reason (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_amountController.text.isNotEmpty) {
                await db.insertAdvance(AdvancesCompanion(
                  workerId: drift.Value(widget.worker.id),
                  amount: drift.Value(double.parse(_amountController.text)),
                  date: drift.Value(DateTime.now()),
                  reason: drift.Value(_reasonController.text),
                ));
                _amountController.clear();
                _reasonController.clear();
                if (mounted) Navigator.pop(ctx);
                setState(() {});
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Advances: ${widget.worker.name}')),
      body: FutureBuilder<List<Advance>>(
        future: db.getAdvancesForWorker(widget.worker.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final advances = snapshot.data!;
          final totalAdvance = advances.fold(0.0, (sum, item) => sum + item.amount);

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.red[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Outstanding', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      '₹${totalAdvance.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: advances.isEmpty
                    ? const Center(child: Text('No advances taken.'))
                    : ListView.builder(
                        itemCount: advances.length,
                        itemBuilder: (context, index) {
                          final advance = advances[index];
                          return ListTile(
                            leading: const Icon(Icons.money_off, color: Colors.orange),
                            title: Text('₹${advance.amount.toStringAsFixed(0)}'),
                            subtitle: Text('${DateFormat('MMM d').format(advance.date)} • ${advance.reason ?? ""}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.grey),
                              onPressed: () async {
                                await db.deleteAdvance(advance.id);
                                setState(() {});
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAdvanceDialog(context, db),
        child: const Icon(Icons.add),
      ),
    );
  }
}
