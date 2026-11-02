import 'package:fit_for_food_flutter_project/domain/food.dart';
import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Searches the bundled catalog and logs a portion of the chosen food.
class AddFoodPage extends StatefulWidget {
  const AddFoodPage({super.key, this.initialMeal});

  final MealType? initialMeal;

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  String _query = '';
  FoodCategory? _category;

  Future<void> _pick(Food food) async {
    final controller = context.read<TrackerController>();
    final meal = widget.initialMeal ?? MealType.forTime(controller.now);
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: controller,
        child: PortionSheet(food: food, initialMeal: meal),
      ),
    );
    if (added == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<TrackerController>().catalog;
    final results = catalog.search(_query, category: _category);
    return Scaffold(
      appBar: AppBar(title: const Text('Add food')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              key: const Key('addFood.search'),
              hintText: 'Search foods',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final c in [null, ...FoodCategory.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c?.label ?? 'All'),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('No foods match your search'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final f = results[i];
                      return ListTile(
                        title: Text(f.name),
                        subtitle: Text(
                          '${f.kcal.round()} kcal per 100 ${f.unit} · '
                          '${f.servingLabel} (${f.servingGrams.round()} ${f.unit})',
                        ),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () => _pick(f),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet to choose the portion size and the meal.
class PortionSheet extends StatefulWidget {
  const PortionSheet({
    super.key,
    required this.food,
    required this.initialMeal,
  });

  final Food food;
  final MealType initialMeal;

  @override
  State<PortionSheet> createState() => _PortionSheetState();
}

class _PortionSheetState extends State<PortionSheet> {
  late final TextEditingController _amount;
  late MealType _meal;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.food.servingGrams.round().toString(),
    );
    _meal = widget.initialMeal;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_amount.text.replaceAll(',', '.'));

  Future<void> _add() async {
    final amount = _value;
    if (amount == null || amount <= 0) return;
    await context.read<TrackerController>().addFood(widget.food, amount, _meal);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final theme = Theme.of(context);
    final amount = _value;
    final valid = amount != null && amount > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(food.name, style: theme.textTheme.titleLarge),
          Text(
            food.category.label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('portion.amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'Portion',
              suffixText: food.unit,
              errorText: valid ? null : 'Enter a portion size',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final factor in const [0.5, 1.0, 2.0])
                ActionChip(
                  label: Text(_servingText(factor)),
                  onPressed: () => setState(
                    () => _amount.text = (food.servingGrams * factor)
                        .round()
                        .toString(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<MealType>(
            showSelectedIcon: false,
            segments: [
              for (final m in MealType.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_meal},
            onSelectionChanged: (s) => setState(() => _meal = s.first),
          ),
          const SizedBox(height: 16),
          Text(
            valid ? '${food.kcalFor(amount).round()} kcal' : '-',
            key: const Key('portion.kcal'),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('portion.add'),
            onPressed: valid ? _add : null,
            icon: const Icon(Icons.add),
            label: const Text('Add to diary'),
          ),
        ],
      ),
    );
  }

  String _servingText(double factor) {
    final label = factor == 1 ? '1 serving' : '$factor x serving';
    return '$label (${(widget.food.servingGrams * factor).round()} ${widget.food.unit})';
  }
}
