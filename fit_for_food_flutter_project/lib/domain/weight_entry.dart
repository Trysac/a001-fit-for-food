/// Body weight recorded on a given day (`yyyy-MM-dd`).
class WeightEntry {
  const WeightEntry({required this.day, required this.weightKg});

  final String day;
  final double weightKg;

  Map<String, Object?> toJson() => {'day': day, 'weightKg': weightKg};

  factory WeightEntry.fromJson(Map<String, Object?> json) => WeightEntry(
        day: json['day'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
      );
}
