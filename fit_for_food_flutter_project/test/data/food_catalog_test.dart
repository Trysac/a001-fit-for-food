import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FoodCatalog catalog;

  setUpAll(() async {
    catalog = await FoodCatalog.load();
  });

  test('bundled dataset has 80-150 valid foods with unique ids', () {
    expect(catalog.foods.length, inInclusiveRange(80, 150));
    final ids = catalog.foods.map((f) => f.id).toSet();
    expect(ids.length, catalog.foods.length);
    for (final f in catalog.foods) {
      expect(f.kcal, inInclusiveRange(0, 900), reason: f.name);
      expect(
        f.protein + f.carbs + f.fat,
        lessThanOrEqualTo(100.5),
        reason: f.name,
      );
      expect(f.servingGrams, greaterThan(0), reason: f.name);
      expect(f.unit, anyOf('g', 'ml'), reason: f.name);
    }
  });

  test('every category has foods', () {
    for (final category in FoodCategory.values) {
      expect(
        catalog.foods.where((f) => f.category == category),
        isNotEmpty,
        reason: category.name,
      );
    }
  });

  test('search is case-insensitive, matches all words, prefix first', () {
    final rice = catalog.search('RICE');
    expect(rice, isNotEmpty);
    expect(rice.every((f) => f.name.toLowerCase().contains('rice')), isTrue);
    expect(rice.first.name.toLowerCase(), startsWith('rice'));

    expect(catalog.search('brown rice').map((f) => f.id), [
      'brown_rice_cooked',
    ]);
    expect(catalog.search('zzzz'), isEmpty);
  });

  test('search can filter by category and returns all for empty query', () {
    final drinks = catalog.search('', category: FoodCategory.drink);
    expect(drinks, isNotEmpty);
    expect(drinks.every((f) => f.category == FoodCategory.drink), isTrue);
    expect(catalog.search('').length, catalog.foods.length);
  });

  test('looks foods up by id', () {
    expect(catalog.byId('banana')!.name, 'Banana');
    expect(catalog.byId('missing'), isNull);
  });
}
