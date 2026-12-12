import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final MealApi api;
  final FavoritesStorage storage;
  final String categoryName;
  final String categoryThumbnail;

  const MealListScreen({
    super.key,
    required this.api,
    required this.storage,
    required this.categoryName,
    required this.categoryThumbnail,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  late Future<List<Meal>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadMeals();
  }

  Future<List<Meal>> _loadMeals() =>
      widget.api.fetchMealsByCategory(widget.categoryName);
  void _retry() => setState(() => _future = _loadMeals());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _future = _loadMeals());
          await _future;
        },
        child: FutureBuilder<List<Meal>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingView(message: 'Loading meals...');
            }
            if (snapshot.hasError) {
              return ErrorView(message: '${snapshot.error}', onRetry: _retry);
            }
            final meals = snapshot.data ?? <Meal>[];
            if (meals.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No meals found in this category.')),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];
                return MealCard(
                  meal: meal,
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
            );
          },
        ),
      ),
    );
  }
}
