import 'package:flutter_test/flutter_test.dart';

import 'package:food_recipe/models/meal.dart';
import 'package:food_recipe/models/category.dart';

void main() {
  group('Category.fromJson', () {
    test('parses a full category map', () {
      final c = Category.fromJson(const {
        'idCategory': '1',
        'strCategory': 'Seafood',
        'strCategoryThumb': 'https://example.com/s.png',
        'strCategoryDescription': 'Seafood dishes.',
      });
      expect(c.name, 'Seafood');
    });
    test('missing fields fall back to empty strings', () {
      expect(Category.fromJson(const <String, dynamic>{}).name, '');
    });
  });

  group('Meal.fromJson', () {
    test('collects non-empty ingredients and ignores empty slots', () {
      final m = Meal.fromJson(const {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strYoutube': 'https://youtu.be/x',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': 'water',
        'strMeasure2': '1/2 cup',
        'strIngredient3': '',
        'strMeasure3': '',
      });
      expect(m.ingredients.length, 2);
      expect(m.ingredients.first, '3/4 cup soy sauce');
      expect(m.hasYoutube, isTrue);
    });
    test('list-item JSON parses with empty ingredients', () {
      final m = Meal.fromJson(const {
        'idMeal': '52772',
        'strMeal': 'Chicken',
        'strMealThumb': 'https://example.com/t.jpg',
      });
      expect(m.ingredients, isEmpty);
      expect(m.hasDetails, isFalse);
    });
    test('toJson/fromStorage round-trips the saved favorite', () {
      final m = Meal.fromJson(const {
        'idMeal': '1',
        'strMeal': 'Salad',
        'strMealThumb': 'https://example.com/s.jpg',
        'strIngredient1': 'lettuce',
        'strMeasure1': '2 cups',
      });
      final restored = Meal.fromStorage(m.toJson());
      expect(restored.ingredients, ['2 cups lettuce']);
    });
  });
}
