import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/nutrition.dart';

/// One logged portion of a food. Nutrition is copied at logging time so
/// history stays stable if the catalog changes.
class FoodEntry {
  const FoodEntry({
    required this.id,
    required this.foodId,
    required this.foodName,
    required this.day,
    required this.meal,
    required this.amount,
    required this.unit,
    required this.nutrition,
  });

  factory FoodEntry.fromFood({
    required String id,
    required Food food,
    required String day,
    required MealType meal,
    required double amount,
  }) {
    final ratio = amount / 100;
    return FoodEntry(
      id: id,
      foodId: food.id,
      foodName: food.name,
      day: day,
      meal: meal,
      amount: amount,
      unit: food.unit,
      nutrition: Nutrition(
        kcal: food.kcal * ratio,
        protein: food.protein * ratio,
        carbs: food.carbs * ratio,
        fat: food.fat * ratio,
      ),
    );
  }

  final String id;
  final String foodId;
  final String foodName;

  /// Day key in `yyyy-MM-dd` format.
  final String day;
  final MealType meal;

  /// Portion size in grams (or ml).
  final double amount;
  final String unit;
  final Nutrition nutrition;

  Map<String, Object?> toJson() => {
        'id': id,
        'foodId': foodId,
        'foodName': foodName,
        'day': day,
        'meal': meal.name,
        'amount': amount,
        'unit': unit,
        'kcal': nutrition.kcal,
        'protein': nutrition.protein,
        'carbs': nutrition.carbs,
        'fat': nutrition.fat,
      };

  factory FoodEntry.fromJson(Map<String, Object?> json) {
    return FoodEntry(
      id: json['id'] as String,
      foodId: json['foodId'] as String,
      foodName: json['foodName'] as String,
      day: json['day'] as String,
      meal: MealType.fromName(json['meal'] as String),
      amount: (json['amount'] as num).toDouble(),
      unit: (json['unit'] as String?) ?? 'g',
      nutrition: Nutrition(
        kcal: (json['kcal'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
      ),
    );
  }
}
