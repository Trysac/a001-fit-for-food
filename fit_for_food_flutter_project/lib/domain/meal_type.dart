/// The meal a food entry belongs to.
enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snack');

  const MealType(this.label);

  final String label;

  static MealType fromName(String name) => MealType.values.firstWhere(
    (m) => m.name == name,
    orElse: () => MealType.snack,
  );

  /// A sensible default meal for the given time of day.
  static MealType forTime(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 11) return MealType.breakfast;
    if (hour >= 11 && hour < 16) return MealType.lunch;
    if (hour >= 18 && hour < 23) return MealType.dinner;
    return MealType.snack;
  }
}
