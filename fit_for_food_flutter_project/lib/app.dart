import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/onboarding/onboarding_page.dart';
import 'package:fit_for_food_flutter_project/ui/today/today_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FitForFoodApp extends StatelessWidget {
  const FitForFoodApp({super.key, required this.controller});

  final TrackerController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        title: 'Fit For Food',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.green),
        home: Consumer<TrackerController>(
          builder: (context, c, _) =>
              c.hasProfile ? const TodayPage() : const OnboardingPage(),
        ),
      ),
    );
  }
}
