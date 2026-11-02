import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/state/demo_seed.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('demo data uses foods that exist in the bundled catalog', () async {
    final catalog = await FoodCatalog.load();
    final controller = TrackerController(
      store: InMemoryKeyValueStore(),
      catalog: catalog,
      clock: () => DateTime(2026, 3, 10, 12),
    );
    await seedDemoData(controller);

    expect(controller.hasProfile, isTrue);
    expect(controller.weights.length, 14);
    final history = controller.kcalHistory(14);
    expect(history.every((d) => d.value > 0), isTrue);
    // Every planned food id must resolve: 3 rotating plans of 7, 8 and 7
    // items over 13 past days (96 entries) plus breakfast and lunch today.
    final total = [
      for (var d = 1; d <= 10; d++) '2026-03-${'$d'.padLeft(2, '0')}',
      '2026-02-25',
      '2026-02-26',
      '2026-02-27',
      '2026-02-28',
    ].map((day) => controller.entriesFor(day).length).reduce((a, b) => a + b);
    expect(controller.entriesFor('2026-03-10').length, 4);
    expect(total, 100);
  });
}
