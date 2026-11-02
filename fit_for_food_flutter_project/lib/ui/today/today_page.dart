import 'package:fit_for_food_flutter_project/domain/food_entry.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/domain/nutrition.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/add_food/add_food_page.dart';
import 'package:fit_for_food_flutter_project/ui/theme.dart';
import 'package:fit_for_food_flutter_project/ui/today/calorie_ring.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Today's diary: calorie ring, macros and the meals logged so far.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  static Future<void> openAddFood(BuildContext context, [MealType? meal]) {
    final controller = context.read<TrackerController>();
    return Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: AddFoodPage(initialMeal: meal),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackerController>();
    final targets = controller.targets!;
    final totals = controller.todayTotals;
    final entries = controller.todayEntries;
    final theme = Theme.of(context);
    final remaining = targets.kcal - totals.kcal.round();

    final summary = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CalorieRing(consumed: totals.kcal, target: targets.kcal),
            const SizedBox(height: 12),
            Text(
              remaining >= 0
                  ? '$remaining kcal left'
                  : '${-remaining} kcal over target',
              key: const Key('today.remaining'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: remaining >= 0
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              targets.goal.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MacroBar(
                    'Protein',
                    totals.protein,
                    targets.proteinGrams,
                    MacroColors.protein,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MacroBar(
                    'Carbs',
                    totals.carbs,
                    targets.carbsGrams,
                    MacroColors.carbs,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MacroBar(
                    'Fat',
                    totals.fat,
                    targets.fatGrams,
                    MacroColors.fat,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final meals = Column(
      children: [
        for (final meal in MealType.values) ...[
          _MealCard(
            meal: meal,
            entries: entries.where((e) => e.meal == meal).toList(),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 72),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, ${controller.profile!.name}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              DateFormat('EEEE, MMMM d').format(controller.now),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('today.addFood'),
        onPressed: () => openAddFood(context),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: summary),
                          const SizedBox(width: 16),
                          Expanded(flex: 3, child: meals),
                        ],
                      )
                    : Column(
                        children: [summary, const SizedBox(height: 16), meals],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar(this.label, this.grams, this.target, this.color);

  final String label;
  final double grams;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: target == 0 ? 0 : (grams / target).clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${grams.round()} / $target g',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.entries});

  final MealType meal;
  final List<FoodEntry> entries;

  static IconData iconFor(MealType meal) => switch (meal) {
    MealType.breakfast => Icons.free_breakfast_outlined,
    MealType.lunch => Icons.lunch_dining_outlined,
    MealType.dinner => Icons.dinner_dining_outlined,
    MealType.snack => Icons.cookie_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = Nutrition.sum(entries.map((e) => e.nutrition)).kcal;
    final controller = context.read<TrackerController>();
    return Card(
      key: Key('meal.${meal.name}'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: Icon(iconFor(meal)),
            ),
            title: Text(
              meal.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              entries.isEmpty
                  ? 'Nothing logged yet'
                  : '${total.round()} kcal · ${entries.length} '
                        '${entries.length == 1 ? 'item' : 'items'}',
            ),
            trailing: IconButton(
              tooltip: 'Add to ${meal.label.toLowerCase()}',
              icon: const Icon(Icons.add),
              onPressed: () => TodayPage.openAddFood(context, meal),
            ),
          ),
          for (final e in entries)
            ListTile(
              dense: true,
              title: Text(e.foodName),
              subtitle: Text('${e.amount.round()} ${e.unit}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${e.nutrition.kcal.round()} kcal'),
                  IconButton(
                    tooltip: 'Remove ${e.foodName}',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => controller.removeEntry(e.id),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
