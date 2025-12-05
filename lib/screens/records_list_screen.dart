import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';
import '../models/health_record.dart';
import 'add_edit_record_screen.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});
  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  DateTime? _filterDate;
  final List<HealthRecord> _filteredResults = [];
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final list = _isSearching ? _filteredResults : provider.records;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records',
            style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _selectDate,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Search by Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    keyboardType: TextInputType.datetime,
                    onChanged: (value) {
                      setState(() {
                        _filterDate = _parseDate(value);
                        _isSearching = _filterDate != null;
                        if (_filterDate != null) {
                          _filteredResults.clear();
                          _filteredResults.addAll(provider.records.where(
                              (record) => DateTime.parse(record.date)
                                  .isAtSameMomentAs(_filterDate!)));
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchByDate,
                ),
              ],
            ),
          ),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                    ? const Center(child: Text('No records found'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final r = list[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 0, vertical: 6),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.grey.shade200, width: 1),
                                boxShadow: [
                                  BoxShadow(
                                    // ignore: deprecated_member_use
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                title: Text(
                                  DateFormat.yMMMd()
                                      .format(DateTime.parse(r.date)),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _SubtitleChip(
                                          icon: Icons.directions_walk,
                                          label: '${r.steps} steps',
                                          color: Colors.green),
                                      const SizedBox(width: 3),
                                      _SubtitleChip(
                                          icon: Icons.local_fire_department,
                                          label: '${r.calories} cal',
                                          color: Colors.red),
                                      const SizedBox(width: 3),
                                      _SubtitleChip(
                                          icon: Icons.local_drink,
                                          label: '${r.water} ml',
                                          color: Colors.blue),
                                    ],
                                  ),
                                ),
                                trailing: PopupMenuButton(
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      child: const Text('Edit'),
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                AddEditRecordScreen(record: r)),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      child: const Text('Delete',
                                          style: TextStyle(color: Colors.red)),
                                      onTap: () => _deleteConfirmation(
                                          context, provider, r.id!),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (selectedDate != null && selectedDate != _filterDate) {
      setState(() {
        _filterDate = selectedDate;
        _searchController.text = DateFormat('yyyy-MM-dd').format(_filterDate!);
      });
    }
  }

  void _searchByDate() {
    final provider = context.read<HealthProvider>();
    if (_filterDate != null) {
      setState(() {
        _filteredResults.clear();
        _filteredResults.addAll(provider.records.where((record) =>
            DateTime.parse(record.date).isAtSameMomentAs(_filterDate!)));
        _isSearching = true;
      });
    }
  }

  DateTime? _parseDate(String value) {
    try {
      return DateTime.parse(value);
    } catch (e) {
      return null;
    }
  }

  void _deleteConfirmation(
      BuildContext context, HealthProvider provider, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await provider.deleteRecord(id);
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SubtitleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SubtitleChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 14, color: color),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      // ignore: deprecated_member_use
      backgroundColor: color.withOpacity(0.1),
      // ignore: deprecated_member_use
      side: BorderSide(color: color.withOpacity(0.2)),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
