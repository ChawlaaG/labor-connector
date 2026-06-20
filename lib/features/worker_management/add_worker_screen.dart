import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../core/database/app_database.dart';

class AddWorkerScreen extends StatefulWidget {
  final Worker? worker;
  const AddWorkerScreen({super.key, this.worker});

  @override
  State<AddWorkerScreen> createState() => _AddWorkerScreenState();
}

class _AddWorkerScreenState extends State<AddWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _skillController;
  late TextEditingController _wageController;
  int? _selectedCompanyId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.worker?.name ?? '');
    _phoneController = TextEditingController(text: widget.worker?.phone ?? '');
    _skillController = TextEditingController(text: widget.worker?.skill ?? '');
    _wageController = TextEditingController(text: widget.worker?.wageOverride?.toString() ?? '');
    _selectedCompanyId = widget.worker?.assignedCompanyId;
  }

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<AppDatabase>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text(widget.worker != null ? 'Edit Worker' : 'Add Worker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skillController,
                decoration: const InputDecoration(labelText: 'Skill (e.g. Mason)', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Company>>(
                future: db.getAllCompanies(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  return DropdownButtonFormField<int>(
                    value: _selectedCompanyId,
                    decoration: const InputDecoration(labelText: 'Assign to Company', border: OutlineInputBorder()),
                    items: snapshot.data!.map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.name));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedCompanyId = v),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _wageController,
                decoration: const InputDecoration(labelText: 'Wage Override (Optional)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final companion = WorkersCompanion(
                      name: drift.Value(_nameController.text),
                      phone: drift.Value(_phoneController.text),
                      skill: drift.Value(_skillController.text),
                      assignedCompanyId: drift.Value(_selectedCompanyId),
                      wageOverride: _wageController.text.isNotEmpty
                          ? drift.Value(double.parse(_wageController.text))
                          : const drift.Value.absent(),
                    );

                    if (widget.worker != null) {
                       await db.updateWorker(companion.copyWith(id: drift.Value(widget.worker!.id)));
                    } else {
                       await db.insertWorker(companion);
                    }
                    if (mounted) Navigator.pop(context);
                  }
                },
                child: Text(widget.worker != null ? 'Update Worker' : 'Save Worker'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
