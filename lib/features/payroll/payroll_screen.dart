import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../core/database/app_database.dart';
import 'pdf_service.dart';

class PayrollScreen extends StatelessWidget {
  const PayrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Payroll Summary')),
      body: FutureBuilder<List<Worker>>(
        future: db.getAllWorkers(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final worker = snapshot.data![index];
              return _PayrollCard(worker: worker, db: db);
            },
          );
        },
      ),
    );
  }
}

class _PayrollCard extends StatelessWidget {
  final Worker worker;
  final AppDatabase db;

  const _PayrollCard({required this.worker, required this.db});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        db.getAttendanceForWorker(worker.id),
        db.getAdvancesForWorker(worker.id),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final attendance = snapshot.data![0] as List<AttendanceData>;
        final advances = snapshot.data![1] as List<Advance>;

        final presentDays = attendance.where((a) => a.status == 'Present').length;
        final totalEarned = presentDays * (worker.wageOverride ?? 500.0);
        final totalAdvances = advances.fold(0.0, (sum, item) => sum + item.amount);
        final netPay = totalEarned - totalAdvances;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(worker.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('Present: $presentDays Days'),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${netPay.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: netPay >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                        if (totalAdvances > 0)
                          Text(
                            '- ₹${totalAdvances.toStringAsFixed(0)} Adv',
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ),
                const Divider(),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      final pdfData = await PdfService().generatePayrollPdf(worker, attendance, advances);
                      await Printing.sharePdf(bytes: pdfData, filename: 'payslip_${worker.name}.pdf');
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Share Slip'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
