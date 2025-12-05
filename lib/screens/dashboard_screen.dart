import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/health_provider.dart';
import '../providers/theme_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final today = DateFormat.yMMMd().format(DateTime.now());
    final water = provider.totalWaterToday();
    final steps =
        provider.records.isNotEmpty ? provider.records.first.steps : 0;
    final calories =
        provider.records.isNotEmpty ? provider.records.first.calories : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMate',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        
            Text('Welcome Back!',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(today,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey)),
            const SizedBox(height: 24),

            Flexible(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
                padding: EdgeInsets.zero,
                children: [
                  _MetricCard(
                    title: 'Water Intake',
                    value: '$water ml',
                    icon: Icons.local_drink,
                    color: Colors.blue,
                    subtitle: 'Hydration',
                  ),
                  _MetricCard(
                    title: 'Steps Walked',
                    value: steps.toString(),
                    icon: Icons.directions_walk,
                    color: Colors.green,
                    subtitle: 'Activity',
                  ),
                  _MetricCard(
                    title: 'Calories Burned',
                    value: '$calories kcal',
                    icon: Icons.local_fire_department,
                    color: Colors.red,
                    subtitle: 'Energy',
                  ),
                  _MetricCard(
                    title: 'Records',
                    value: provider.records.length.toString(),
                    icon: Icons.list_alt,
                    color: Colors.teal,
                    subtitle: 'Entries',
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('$title: $value')));
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              color.withValues(alpha: 0.12),
              color.withValues(alpha: 0.04)
            ], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4)),
            ],
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Text(value,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ]),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ]),
        ),
      ),
    );
  }
}
