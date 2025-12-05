import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:intl/intl.dart';

import '../models/health_record.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';

class AddEditRecordScreen extends StatefulWidget {
  final HealthRecord? record;
  const AddEditRecordScreen({this.record, super.key});
  @override
  State<AddEditRecordScreen> createState() => _AddEditRecordScreenState();
}

class _AddEditRecordScreenState extends State<AddEditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  final _stepsCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _waterCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final r = widget.record;

    _date = r != null ? DateTime.parse(r.date) : DateTime.now();

    _stepsCtrl.text = r?.steps.toString() ?? '';
    _calCtrl.text = r?.calories.toString() ?? '';
    _waterCtrl.text = r?.water.toString() ?? '';
  }

  @override
  void dispose() {
    _stepsCtrl.dispose();
    _calCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isEdit = widget.record != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Record' : 'Add Record',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(children: [
           
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today, color: Colors.blue),
                  const SizedBox(width: 12),
                  Text(DateFormat.yMMMd().format(_date),
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
            const SizedBox(height: 16),

          
            TextFormField(
              controller: _stepsCtrl,
              decoration: InputDecoration(
                labelText: 'Steps walked',
                hintText: 'Enter steps',
                prefixIcon:
                    const Icon(Icons.directions_walk, color: Colors.green),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || v.isEmpty) ? 'Enter steps' : null,
            ),
            const SizedBox(height: 16),

           
            TextFormField(
              controller: _calCtrl,
              decoration: InputDecoration(
                labelText: 'Calories burned',
                hintText: 'Enter calories',
                prefixIcon:
                    const Icon(Icons.local_fire_department, color: Colors.red),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter calories' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _waterCtrl,
              decoration: InputDecoration(
                labelText: 'Water intake (ml)',
                hintText: 'Enter water intake',
                prefixIcon: const Icon(Icons.local_drink, color: Colors.blue),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>(v == null || v.isEmpty) ? 'Enter water intake' : null,
            ),
            const SizedBox(height: 24),

         
            ElevatedButton(
              onPressed:
                  _isLoading ? null : () => _submitForm(provider, isEdit),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white)))
                  : Text(isEdit ? 'Update' : 'Add',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ),
    );
  }

  void _submitForm(HealthProvider provider, bool isEdit) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final record = HealthRecord(
        id: widget.record?.id,
        date: _date.toIso8601String().substring(0, 10),
        steps: int.parse(_stepsCtrl.text),
        calories: int.parse(_calCtrl.text),
        water: int.parse(_waterCtrl.text),
      );

      if (isEdit) {
        await provider.updateRecord(record);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Record updated!')));
        }
      } else {
        await provider.addRecord(record);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Record added!')));
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
