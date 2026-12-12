import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final FavoritesStorage storage;
  final MealApi api;
  const FavoritesScreen({super.key, required this.storage, required this.api});

  @override
  FavoritesScreenState createState() => FavoritesScreenState();
}

class FavoritesScreenState extends State<FavoritesScreen> {
  List<Meal> _meals = [];

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    await widget.storage.load();
    if (mounted) setState(() => _meals = List<Meal>.from(widget.storage.meals));
  }

  Future<void> _remove(Meal meal) async {
    await widget.storage.remove(meal.id);
    await reload();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${meal.name} from favorites')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _meals.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 56,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  const Text('No favorites yet.'),
                  const SizedBox(height: 4),
                  const Text(
                    'Open a recipe and tap the heart to save it here.',
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _meals.length,
              itemBuilder: (context, index) {
                final meal = _meals[index];
                return MealCard(
                  meal: meal,
                  trailing: IconButton(
                    tooltip: 'Remove favorite',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _remove(meal),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MealDetailScreen(
                        api: widget.api,
                        storage: widget.storage,
                        meal: meal,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
