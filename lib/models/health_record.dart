class HealthRecord {
  int? id;
  String date;
  int steps;
  int calories;
  int water;

  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  factory HealthRecord.fromMap(Map<String, dynamic> m) => HealthRecord(
        id: m['id'] as int?,
        date: m['date'] as String,
        steps: m['steps'] as int,
        calories: m['calories'] as int,
        water: m['water'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'steps': steps,
        'calories': calories,
        'water': water,
      };
}
