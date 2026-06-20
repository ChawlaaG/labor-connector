import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import 'package:intl/intl.dart';
import '../../core/database/app_database.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Column(
        children: [
          _buildDateSelector(),
          Expanded(
            child: FutureBuilder<List<Worker>>(
              future: db.getAllWorkers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No workers found.'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final worker = snapshot.data![index];
                    return _buildWorkerAttendanceCard(db, worker);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[200],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1))),
          ),
          Text(
            DateFormat('EEEE, MMM d').format(_selectedDate),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1))),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerAttendanceCard(AppDatabase db, Worker worker) {
    // Simplified: Just shows buttons to mark attendance. 
    // Ideally, we fetch existing attendanceRecord for this date.
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(child: Text(worker.name[0])),
                const SizedBox(width: 12),
                Text(worker.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  onPressed: () async {
                    await db.insertAttendance(AttendanceCompanion(
                      workerId: drift.Value(worker.id),
                      date: drift.Value(_selectedDate),
                      status: const drift.Value('Present'),
                      hoursWorked: const drift.Value(8.0),
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked Present')));
                  },
                  child: const Text('Present'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  onPressed: () async {
                    await db.insertAttendance(AttendanceCompanion(
                      workerId: drift.Value(worker.id),
                      date: drift.Value(_selectedDate),
                      status: const drift.Value('Absent'),
                      hoursWorked: const drift.Value(0.0),
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked Absent')));
                  },
                  child: const Text('Absent'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
