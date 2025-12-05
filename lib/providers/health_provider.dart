import 'package:flutter/material.dart';
import '../db/health_db.dart';
import '../models/health_record.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> records = [];
  bool loading = false;

  Future<void> loadRecords() async {
    loading = true;
    notifyListeners();
    records = await HealthDB.instance.getAll();
    loading = false;
    notifyListeners();
  }

  Future<void> addRecord(HealthRecord r) async {
    await HealthDB.instance.insert(r);
    await loadRecords();
  }

  Future<void> updateRecord(HealthRecord r) async {
    await HealthDB.instance.update(r);
    await loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    await HealthDB.instance.delete(id);
    await loadRecords();
  }

  Future<List<HealthRecord>> searchByDate(String date) async {
    return await HealthDB.instance.getByDate(date);
  }

  int totalWaterToday() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rec = records.firstWhere(
      (r) => r.date == today,
      orElse: () => HealthRecord(date: today, steps: 0, calories: 0, water: 0),
    );
    return rec.water;
  }
}
