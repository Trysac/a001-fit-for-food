import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/profile/profile_form.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// First-run screen: creates the local profile. No account or password.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to Fit For Food',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tell us a little about you to calculate your daily '
                    'calorie target. Everything stays on this device.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ProfileForm(
                    submitLabel: 'Create profile',
                    onSubmit: (profile) =>
                        context.read<TrackerController>().saveProfile(profile),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
