/// Energy and macronutrients of a portion or a sum of portions.
class Nutrition {
  const Nutrition({
    this.kcal = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  static const zero = Nutrition();

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  Nutrition operator +(Nutrition other) => Nutrition(
        kcal: kcal + other.kcal,
        protein: protein + other.protein,
        carbs: carbs + other.carbs,
        fat: fat + other.fat,
      );

  static Nutrition sum(Iterable<Nutrition> items) =>
      items.fold(Nutrition.zero, (total, item) => total + item);
}
