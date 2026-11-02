import 'package:fit_for_food_flutter_project/domain/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Form that creates or edits the local [UserProfile].
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  final UserProfile? initial;
  final String submitLabel;
  final ValueChanged<UserProfile> onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _goal;
  late Sex _sex;
  late ActivityLevel _activity;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.name ?? '');
    _age = TextEditingController(text: p == null ? '' : '${p.age}');
    _height = TextEditingController(text: _format(p?.heightCm));
    _weight = TextEditingController(text: _format(p?.weightKg));
    _goal = TextEditingController(text: _format(p?.goalWeightKg));
    _sex = p?.sex ?? Sex.female;
    _activity = p?.activityLevel ?? ActivityLevel.light;
  }

  static String _format(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  @override
  void dispose() {
    for (final c in [_name, _age, _height, _weight, _goal]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parse(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  static FormFieldValidator<String> _range(
    String label,
    double min,
    double max,
    String unit,
  ) {
    return (value) {
      final v = _parse(value);
      if (v == null) return 'Enter your $label';
      if (v < min || v > max) {
        return '${label[0].toUpperCase()}${label.substring(1)} must be '
            'between ${min.toInt()} and ${max.toInt()}$unit';
      }
      return null;
    };
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      UserProfile(
        name: _name.text.trim(),
        sex: _sex,
        age: _parse(_age.text)!.round(),
        heightCm: _parse(_height.text)!,
        weightKg: _parse(_weight.text)!,
        goalWeightKg: _parse(_goal.text)!,
        activityLevel: _activity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('profile.name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Enter your name' : null,
          ),
          gap,
          SegmentedButton<Sex>(
            segments: [
              for (final s in Sex.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_sex},
            onSelectionChanged: (s) => setState(() => _sex = s.first),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('profile.age'),
                  controller: _age,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    suffixText: 'years',
                  ),
                  validator: _range(
                    'age',
                    UserProfile.minAge.toDouble(),
                    UserProfile.maxAge.toDouble(),
                    '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const Key('profile.height'),
                  controller: _height,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: decimal,
                  decoration: const InputDecoration(
                    labelText: 'Height',
                    suffixText: 'cm',
                  ),
                  validator: _range(
                    'height',
                    UserProfile.minHeightCm,
                    UserProfile.maxHeightCm,
                    ' cm',
                  ),
                ),
              ),
            ],
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('profile.weight'),
                  controller: _weight,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: decimal,
                  decoration: const InputDecoration(
                    labelText: 'Current weight',
                    suffixText: 'kg',
                  ),
                  validator: _range(
                    'weight',
                    UserProfile.minWeightKg,
                    UserProfile.maxWeightKg,
                    ' kg',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const Key('profile.goal'),
                  controller: _goal,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: decimal,
                  decoration: const InputDecoration(
                    labelText: 'Goal weight',
                    suffixText: 'kg',
                  ),
                  validator: _range(
                    'goal weight',
                    UserProfile.minWeightKg,
                    UserProfile.maxWeightKg,
                    ' kg',
                  ),
                ),
              ),
            ],
          ),
          gap,
          DropdownButtonFormField<ActivityLevel>(
            initialValue: _activity,
            isExpanded: true,
            selectedItemBuilder: (context) => [
              for (final a in ActivityLevel.values) Text(a.label),
            ],
            decoration: const InputDecoration(
              labelText: 'Activity level',
              prefixIcon: Icon(Icons.directions_run),
            ),
            items: [
              for (final a in ActivityLevel.values)
                DropdownMenuItem(
                  value: a,
                  child: Text(
                    '${a.label} - ${a.description}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (a) => setState(() => _activity = a ?? _activity),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('profile.submit'),
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
