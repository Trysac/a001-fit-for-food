/// Category of a food in the bundled catalog.
enum FoodCategory {
  fruit('Fruits'),
  vegetable('Vegetables'),
  grain('Grains & bread'),
  protein('Meat, fish & eggs'),
  dairy('Dairy'),
  legume('Legumes, nuts & seeds'),
  fat('Oils, sauces & sweeteners'),
  drink('Drinks'),
  snack('Snacks & sweets'),
  dish('Dishes');

  const FoodCategory(this.label);

  final String label;
}

/// A food from the bundled catalog. Nutrition values are per 100 g
/// (or per 100 ml for drinks).
class Food {
  const Food({
    required this.id,
    required this.name,
    required this.category,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.servingGrams,
    required this.servingLabel,
    this.unit = 'g',
  });

  final String id;
  final String name;
  final FoodCategory category;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  /// Size of one typical serving, in [unit].
  final double servingGrams;

  /// Human description of one serving, e.g. `1 medium`.
  final String servingLabel;

  /// `g` for solids, `ml` for drinks.
  final String unit;

  factory Food.fromJson(Map<String, Object?> json) {
    return Food(
      id: json['id'] as String,
      name: json['name'] as String,
      category: FoodCategory.values.byName(json['category'] as String),
      kcal: (json['kcal'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      servingGrams: (json['servingGrams'] as num).toDouble(),
      servingLabel: json['servingLabel'] as String,
      unit: (json['unit'] as String?) ?? 'g',
    );
  }

  /// Energy for [amount] grams (or ml).
  double kcalFor(double amount) => kcal * amount / 100;
}
