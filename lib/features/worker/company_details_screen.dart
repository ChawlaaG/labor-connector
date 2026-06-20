import 'package:flutter/material.dart';
import '../../core/database/app_database.dart';

class CompanyDetailsScreen extends StatelessWidget {
  final Company company;

  const CompanyDetailsScreen({super.key, required this.company});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.deepOrange.withOpacity(0.1),
                child: const Icon(Icons.business, size: 40, color: Colors.deepOrange),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              company.role,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              company.name,
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            const Divider(height: 32),
            _DetailRow(icon: Icons.payments, label: 'Daily Wage', value: '₹${company.wage}'),
            const SizedBox(height: 16),
            _DetailRow(icon: Icons.location_on, label: 'Location', value: company.location),
            const SizedBox(height: 16),
            _DetailRow(icon: Icons.access_time, label: 'Hours', value: company.hours),
            const SizedBox(height: 24),
            if (company.description != null) ...[
              const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(company.description!),
            ],
            const Spacer(),
            // No Apply Button - Viewer Mode Only
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_outline, color: Colors.grey),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This is a viewer mode. Contact the contractor directly for application.',
                      style: TextStyle(color: Colors.grey),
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 28, color: Colors.blueAccent),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
