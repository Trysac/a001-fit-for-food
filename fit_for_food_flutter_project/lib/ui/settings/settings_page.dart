import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/profile/profile_form.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Profile summary, appearance, data reset and credits.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const teamMembers = [
    'Trysac',
    'VanderleiPerez',
    'KVeramendi',
    'Milagros Rivera',
    'blueboya',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackerController>();
    final profile = controller.profile!;
    final targets = controller.targets!;
    final theme = Theme.of(context);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              section('Profile'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          profile.name.characters.first.toUpperCase(),
                        ),
                      ),
                      title: Text(profile.name),
                      subtitle: Text(
                        '${profile.sex.label}, ${profile.age} years · '
                        '${profile.heightCm.round()} cm · '
                        '${profile.weightKg.toStringAsFixed(1)} kg',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(
                        'Goal: ${profile.goalWeightKg.toStringAsFixed(1)} kg',
                      ),
                      subtitle: Text(
                        '${targets.goal.label} · '
                        '${targets.kcal} kcal per day',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.directions_run),
                      title: Text(profile.activityLevel.label),
                      subtitle: Text(profile.activityLevel.description),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('settings.editProfile'),
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Edit profile'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: controller,
                            child: const EditProfilePage(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              section('Appearance'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {controller.themeMode},
                    onSelectionChanged: (s) => controller.setThemeMode(s.first),
                  ),
                ),
              ),
              section('Data'),
              Card(
                child: ListTile(
                  key: const Key('settings.reset'),
                  leading: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Reset all data',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  subtitle: const Text(
                    'Delete your profile, food diary and weight history',
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ),
              section('About'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fit For Food', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Fit For Food started as a university team '
                        'project by ${teamMembers.join(', ')}. '
                        'All data stays on this device.',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nutrition values are approximate and for general '
                        'guidance only; they are not medical advice.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = context.read<TrackerController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('Reset all data?'),
        content: const Text(
          'This deletes your profile, food diary and '
          'weight history from this device. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('settings.confirmReset'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 40),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.resetAll();
  }
}

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<TrackerController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ProfileForm(
              initial: controller.profile,
              submitLabel: 'Save changes',
              onSubmit: (profile) async {
                final navigator = Navigator.of(context);
                await controller.saveProfile(profile);
                navigator.pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}
