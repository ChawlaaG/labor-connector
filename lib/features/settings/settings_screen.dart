import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/database/app_database.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;

  Future<void> _backupDatabase() async {
    setState(() => _isLoading = true);
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'db.sqlite'));
      
      if (!await file.exists()) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No database found to backup')));
        return;
      }

      // Fix: Copy to temp directory to avoid permission issues during share
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, 'backup_db.sqlite'));
      await file.copy(tempFile.path);

      final xFile = XFile(tempFile.path);
      await Share.shareXFiles([xFile], text: 'Labor Connector Backup ${DateTime.now()}');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup Failed: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreDatabase() async {
    setState(() => _isLoading = true);
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.single.path != null) {
        final pickedPath = result.files.single.path!;
        final dbFolder = await getApplicationDocumentsDirectory();
        final dbPath = p.join(dbFolder.path, 'db.sqlite');

        // Simple Restore: Overwrite file. 
        // Note: In a real app, you should close the DB connection first or ensure no writes are happening.
        // Since we are SQLite, simple file copy often works if WAL is handled or app is "restarted".
        
        await File(pickedPath).copy(dbPath);

        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: const Text('Restore Successful'),
              content: const Text('Please restart the app to apply the restored data.'),
              actions: [
                TextButton(
                  onPressed: () => exit(0), // Force close to ensure DB re-init on next launch
                  child: const Text('Close App'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Restore Failed: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Data Management', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.download, color: Colors.blue),
                    title: const Text('Backup Data'),
                    subtitle: const Text('Save your database file to phone storage or Google Drive.'),
                    onTap: _backupDatabase,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.upload, color: Colors.red),
                    title: const Text('Restore Data'),
                    subtitle: const Text('Overwrite current data with a backup file. Warning: Current data will be lost.'),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirm Restore'),
                          content: const Text('This will replace all current data with the backup. Are you sure?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _restoreDatabase();
                              },
                              child: const Text('Restore'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text('App Info', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info),
                    title: Text('Version'),
                    trailing: Text('1.1.0 (Private Mode)'),
                  ),
                ),
              ],
            ),
    );
  }
}
