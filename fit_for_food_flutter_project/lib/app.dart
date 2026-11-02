import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/home_shell.dart';
import 'package:fit_for_food_flutter_project/ui/onboarding/onboarding_page.dart';
import 'package:fit_for_food_flutter_project/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FitForFoodApp extends StatelessWidget {
  const FitForFoodApp({
    super.key,
    required this.controller,
    this.initialTab = 0,
    this.navigatorKey,
  });

  final TrackerController controller;

  /// Tab shown first once a profile exists (used by screenshot builds).
  final int initialTab;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: Consumer<TrackerController>(
        builder: (context, c, _) => MaterialApp(
          title: 'Fit For Food',
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: c.themeMode,
          home: c.hasProfile
              ? HomeShell(initialIndex: initialTab)
              : const OnboardingPage(),
        ),
      ),
    );
  }
}
