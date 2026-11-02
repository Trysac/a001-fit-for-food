import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String consumedText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('today.consumed'))).data!;

void main() {
  group('onboarding', () {
    testWidgets('shows a validation message for every missing field', (
      tester,
    ) async {
      final controller = await pumpTestApp(tester);

      await tapVisible(tester, find.byKey(const Key('profile.submit')));

      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter your age'), findsOneWidget);
      expect(find.text('Enter your height'), findsOneWidget);
      expect(find.text('Enter your weight'), findsOneWidget);
      expect(find.text('Enter your goal weight'), findsOneWidget);
      expect(controller.hasProfile, isFalse);
    });

    testWidgets('rejects values out of range', (tester) async {
      final controller = await pumpTestApp(tester);

      await tester.enterText(find.byKey(const Key('profile.name')), 'Ana');
      await tester.enterText(find.byKey(const Key('profile.age')), '5');
      await tester.enterText(find.byKey(const Key('profile.height')), '90');
      await tester.enterText(find.byKey(const Key('profile.weight')), '400');
      await tester.enterText(find.byKey(const Key('profile.goal')), '20');
      await tapVisible(tester, find.byKey(const Key('profile.submit')));

      expect(find.text('Age must be between 14 and 100'), findsOneWidget);
      expect(
        find.text('Height must be between 120 and 230 cm'),
        findsOneWidget,
      );
      expect(find.text('Weight must be between 30 and 300 kg'), findsOneWidget);
      expect(
        find.text('Goal weight must be between 30 and 300 kg'),
        findsOneWidget,
      );
      expect(controller.hasProfile, isFalse);
    });

    testWidgets('valid data creates the profile and opens Today', (
      tester,
    ) async {
      final controller = await pumpTestApp(tester);

      await tester.enterText(find.byKey(const Key('profile.name')), 'Ana');
      await tester.enterText(find.byKey(const Key('profile.age')), '28');
      await tester.enterText(find.byKey(const Key('profile.height')), '165');
      await tester.enterText(find.byKey(const Key('profile.weight')), '64,5');
      await tester.enterText(find.byKey(const Key('profile.goal')), '60');
      await tapVisible(tester, find.byKey(const Key('profile.submit')));

      expect(controller.profile!.name, 'Ana');
      expect(controller.profile!.weightKg, 64.5);
      expect(find.byKey(const Key('today.consumed')), findsOneWidget);
    });
  });

  group('add food', () {
    testWidgets('adding a searched food updates today total', (tester) async {
      final controller = await pumpTestApp(tester, profile: testProfile);
      final target = controller.targets!.kcal;
      expect(consumedText(tester), '0');
      expect(find.text('of $target kcal'), findsOneWidget);
      expect(find.text('$target kcal left'), findsOneWidget);

      await tapVisible(tester, find.byKey(const Key('today.addFood')));
      await tester.enterText(find.byKey(const Key('addFood.search')), 'ban');
      await tester.pumpAndSettle();
      expect(find.text('White rice, cooked'), findsNothing);

      await tapVisible(tester, find.text('Banana'));
      // Default portion is one serving: 118 g of banana = 105 kcal.
      expect(find.text('105 kcal'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('portion.amount')), '200');
      await tester.pumpAndSettle();
      expect(find.text('178 kcal'), findsOneWidget);

      await tapVisible(tester, find.text('Dinner'));
      await tapVisible(tester, find.byKey(const Key('portion.add')));

      expect(consumedText(tester), '178');
      expect(find.text('${target - 178} kcal left'), findsOneWidget);
      expect(find.text('178 kcal · 1 item'), findsOneWidget);
      expect(controller.todayEntries.single.meal, MealType.dinner);
      expect(controller.todayEntries.single.amount, 200);
    });

    testWidgets('an empty portion cannot be added', (tester) async {
      final controller = await pumpTestApp(tester, profile: testProfile);

      await tapVisible(tester, find.byKey(const Key('today.addFood')));
      await tapVisible(tester, find.text('Banana'));
      await tester.enterText(find.byKey(const Key('portion.amount')), '');
      await tester.pumpAndSettle();

      expect(find.text('Enter a portion size'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('portion.add')));
      expect(controller.todayEntries, isEmpty);
    });
  });
}
