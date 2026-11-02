import 'dart:math' as math;

import 'package:fit_for_food_flutter_project/domain/date_key.dart';
import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:fit_for_food_flutter_project/domain/weight_entry.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Charts of daily calories and the weight trend.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackerController>();
    final target = controller.targets!.kcal;
    final history = controller.kcalHistory(_days);
    final logged = history.where((e) => e.value > 0).toList();
    final average = logged.isEmpty
        ? 0
        : logged.map((e) => e.value).reduce((a, b) => a + b) / logged.length;
    final onTarget = logged
        .where((e) => (e.value - target).abs() <= target * 0.1)
        .length;
    final profile = controller.profile!;

    final calories = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily calories',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7 days')),
                    ButtonSegment(value: 30, label: Text('30 days')),
                  ],
                  selected: {_days},
                  onSelectionChanged: (s) => setState(() => _days = s.first),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _Stat(
                  'Average',
                  '${average.round()} kcal',
                  key: const Key('history.average'),
                ),
                _Stat('Target', '$target kcal'),
                _Stat('On target', '$onTarget of ${logged.length} days'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: _CaloriesChart(history: history, target: target),
            ),
          ],
        ),
      ),
    );

    final weight = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Weight',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const Key('history.logWeight'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => _logWeight(context, profile),
                  icon: const Icon(Icons.monitor_weight_outlined),
                  label: const Text('Log weight'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _Stat(
                  'Current',
                  '${_kg(profile.weightKg)} kg',
                  key: const Key('history.currentWeight'),
                ),
                _Stat('Goal', '${_kg(profile.goalWeightKg)} kg'),
                _Stat(
                  'To go',
                  '${_kg((profile.goalWeightKg - profile.weightKg).abs())} kg',
                ),
                _Stat('BMI', profile.bmi.toStringAsFixed(1)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: controller.weights.length < 2
                  ? const Center(
                      child: Text(
                        'Log your weight on two different days '
                        'to see the trend',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _WeightChart(
                      weights: controller.weights,
                      goal: profile.goalWeightKg,
                    ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: calories),
                          const SizedBox(width: 16),
                          Expanded(child: weight),
                        ],
                      )
                    : Column(
                        children: [
                          calories,
                          const SizedBox(height: 16),
                          weight,
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _logWeight(BuildContext context, UserProfile profile) async {
    final controller = context.read<TrackerController>();
    final value = await showDialog<double>(
      context: context,
      builder: (_) => _WeightDialog(initial: profile.weightKg),
    );
    if (value != null) await controller.logWeight(value);
  }
}

String _kg(double v) => v.toStringAsFixed(1);

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CaloriesChart extends StatelessWidget {
  const _CaloriesChart({required this.history, required this.target});

  final List<MapEntry<DateTime, double>> history;
  final int target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = math.max(
      target.toDouble(),
      history.map((e) => e.value).fold(0.0, math.max),
    );
    final barWidth = history.length > 10 ? 6.0 : 18.0;
    final labelEvery = history.length > 10 ? 5 : 1;
    return BarChart(
      BarChartData(
        maxY: (maxValue * 1.15 / 500).ceil() * 500,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 500,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: scheme.outlineVariant, strokeWidth: 0.5),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: target.toDouble(),
              color: scheme.tertiary,
              strokeWidth: 1.5,
              dashArray: const [6, 4],
            ),
          ],
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              '${DateFormat('MMM d').format(history[group.x].key)}\n'
              '${rod.toY.round()} kcal',
              TextStyle(color: scheme.onInverseSurface),
            ),
            getTooltipColor: (_) => scheme.inverseSurface,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 1000,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                final fromEnd = history.length - 1 - i;
                if (fromEnd % labelEvery != 0) return const SizedBox.shrink();
                final day = history[i].key;
                final text = history.length > 10
                    ? DateFormat('d/M').format(day)
                    : DateFormat('E').format(day);
                return SideTitleWidget(
                  meta: meta,
                  child: Text(text, style: const TextStyle(fontSize: 11)),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < history.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: history[i].value,
                  width: barWidth,
                  color: history[i].value > target * 1.1
                      ? scheme.error
                      : scheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.weights, required this.goal});

  final List<WeightEntry> weights;
  final double goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final first = parseDateKey(weights.first.day);
    double x(WeightEntry e) =>
        parseDateKey(e.day).difference(first).inHours / 24;
    final values = [...weights.map((e) => e.weightKg), goal];
    // Even bounds so the 2 kg grid lines and labels line up.
    final minY = ((values.reduce(math.min) - 1) / 2).floor() * 2.0;
    final maxY = ((values.reduce(math.max) + 1) / 2).ceil() * 2.0;
    final span = x(weights.last);
    final xInterval = span <= 7 ? 1.0 : (span / 4).ceilToDouble();
    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        minX: 0,
        maxX: span == 0 ? 1 : span,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: scheme.outlineVariant, strokeWidth: 0.5),
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: goal,
              color: scheme.tertiary,
              strokeWidth: 1.5,
              dashArray: const [6, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                labelResolver: (_) => 'Goal',
                style: TextStyle(color: scheme.tertiary, fontSize: 11),
              ),
            ),
          ],
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => scheme.inverseSurface,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  '${s.y.toStringAsFixed(1)} kg',
                  TextStyle(color: scheme.onInverseSurface),
                ),
            ],
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 2,
              getTitlesWidget: (value, meta) => value % 2 != 0
                  ? const SizedBox.shrink()
                  : SideTitleWidget(
                      meta: meta,
                      child: Text(
                        value.toStringAsFixed(0),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: xInterval,
              getTitlesWidget: (value, meta) => value % xInterval != 0
                  ? const SizedBox.shrink()
                  : SideTitleWidget(
                      meta: meta,
                      child: Text(
                        DateFormat('d/M').format(
                          DateTime(
                            first.year,
                            first.month,
                            first.day + value.round(),
                          ),
                        ),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final e in weights) FlSpot(x(e), e.weightKg)],
            isCurved: true,
            preventCurveOverShooting: true,
            color: scheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({required this.initial});

  final double initial;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial.toStringAsFixed(1),
  );
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final v = double.tryParse(_text.text.trim().replaceAll(',', '.'));
    if (v == null ||
        v < UserProfile.minWeightKg ||
        v > UserProfile.maxWeightKg) {
      setState(() => _error = 'Weight must be between 30 and 300 kg');
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log today\'s weight'),
      content: TextField(
        key: const Key('weight.input'),
        controller: _text,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        decoration: InputDecoration(suffixText: 'kg', errorText: _error),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('weight.save'),
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
