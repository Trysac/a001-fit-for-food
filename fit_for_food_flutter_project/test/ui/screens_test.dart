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

void main() {
  testWidgets('removing an entry from Today updates the total', (tester) async {
    final controller = await pumpTestApp(tester, profile: testProfile);
    await controller.addFood(testFoods.first, 100, MealType.lunch);
    await tester.pumpAndSettle();
    expect(find.text('89 kcal · 1 item'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Remove Banana'));

    expect(controller.todayEntries, isEmpty);
    expect(
      tester.widget<Text>(find.byKey(const Key('today.consumed'))).data,
      '0',
    );
  });

  testWidgets('History shows the average and logs a new weight', (
    tester,
  ) async {
    final controller = await pumpTestApp(tester, profile: testProfile);
    await controller.addFood(testFoods.first, 200, MealType.lunch);
    await tapVisible(tester, find.text('History'));

    expect(
      find.descendant(
        of: find.byKey(const Key('history.average')),
        matching: find.text('178 kcal'),
      ),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const Key('history.logWeight')));
    await tester.enterText(find.byKey(const Key('weight.input')), '500');
    await tapVisible(tester, find.byKey(const Key('weight.save')));
    expect(find.text('Weight must be between 30 and 300 kg'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('weight.input')), '78.5');
    await tapVisible(tester, find.byKey(const Key('weight.save')));

    expect(controller.profile!.weightKg, 78.5);
    expect(
      find.descendant(
        of: find.byKey(const Key('history.currentWeight')),
        matching: find.text('78.5 kg'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Settings edits the profile', (tester) async {
    final controller = await pumpTestApp(tester, profile: testProfile);
    await tapVisible(tester, find.text('Settings'));
    await tapVisible(tester, find.byKey(const Key('settings.editProfile')));

    await tester.enterText(find.byKey(const Key('profile.name')), 'Lucho');
    await tapVisible(tester, find.byKey(const Key('profile.submit')));

    expect(controller.profile!.name, 'Lucho');
    expect(find.text('Lucho'), findsOneWidget);
  });

  testWidgets(
    'Settings reset asks for confirmation and returns to onboarding',
    (tester) async {
      final controller = await pumpTestApp(tester, profile: testProfile);
      await controller.addFood(testFoods.first, 100, MealType.lunch);
      await tapVisible(tester, find.text('Settings'));

      await tapVisible(tester, find.byKey(const Key('settings.reset')));
      await tapVisible(tester, find.text('Cancel'));
      expect(controller.hasProfile, isTrue);

      await tapVisible(tester, find.byKey(const Key('settings.reset')));
      await tapVisible(tester, find.byKey(const Key('settings.confirmReset')));

      expect(controller.hasProfile, isFalse);
      expect(controller.todayEntries, isEmpty);
      expect(find.text('Create profile'), findsOneWidget);
    },
  );

  testWidgets('dark theme setting is applied and persisted', (tester) async {
    final controller = await pumpTestApp(tester, profile: testProfile);
    await tapVisible(tester, find.text('Settings'));
    await tapVisible(tester, find.text('Dark'));

    expect(controller.themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('wide screens use a navigation rail', (tester) async {
    await pumpTestApp(
      tester,
      profile: testProfile,
      size: const Size(1280, 800),
    );
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
