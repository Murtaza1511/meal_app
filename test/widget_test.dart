import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_app/domain/entities/meal.dart';
import 'package:meal_app/presentation/providers/meal_providers.dart';
import 'package:meal_app/presentation/widgets/meal_card.dart';

void main() {
  testWidgets('MealCard displays meal name and category', (WidgetTester tester) async {
    const meal = Meal(
      id: '1',
      name: 'Test Meal',
      category: 'Test Category',
      area: 'Test Area',
      instructions: 'Test Instructions',
      thumbnailUrl: 'https://test.com/image.jpg',
      ingredients: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MealCard(meal: meal, viewMode: ViewMode.grid),
        ),
      ),
    );

    expect(find.text('Test Meal'), findsOneWidget);
    expect(find.text('Test Category | Test Area'), findsOneWidget);
  });

  testWidgets('Search bar allows typing', (WidgetTester tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Search...'),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chicken');
    expect(controller.text, 'Chicken');
  });
}
