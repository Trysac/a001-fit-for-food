import 'package:fit_for_food_flutter_project/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on the login page', (tester) async {
    await tester.pumpWidget(const AppState());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
  });
}
