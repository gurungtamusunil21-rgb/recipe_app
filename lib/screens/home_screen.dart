import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/about_dialog.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final MealApi api;
  final FavoritesStorage storage;
  const HomeScreen({super.key, required this.api, required this.storage});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Category>> _future;
  bool _randomBusy = false;

  @override
  void initState() {
    super.initState();
    _future = _loadCategories();
  }

  Future<List<Category>> _loadCategories() => widget.api.fetchCategories();

  void _retry() => setState(() => _future = _loadCategories());

  Future<void> _openRandomMeal() async {
    if (_randomBusy) return;
    setState(() => _randomBusy = true);
    try {
      final Meal? meal = await widget.api.fetchRandomMeal();
      if (!mounted) return;
      if (meal == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not find a random meal. Try again.'),
          ),
        );
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(
            api: widget.api,
            storage: widget.storage,
            meal: meal,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load a random meal: $error')),
      );
    } finally {
      if (mounted) setState(() => _randomBusy = false);
    }
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealListScreen(
          api: widget.api,
          storage: widget.storage,
          categoryName: category.name,
          categoryThumbnail: category.thumbnail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Glamorous Food Recipes'),
        actions: [
          IconButton(
            tooltip: 'Random meal',
            onPressed: _randomBusy ? null : _openRandomMeal,
            icon: _randomBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.shuffle),
          ),
          IconButton(
            tooltip: 'About',
            onPressed: () => openAboutDialog(context),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _future = _loadCategories());
          await _future;
        },
        child: FutureBuilder<List<Category>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingView(message: 'Loading categories...');
            }
            if (snapshot.hasError) {
              return ErrorView(message: '${snapshot.error}', onRetry: _retry);
            }
            final categories = snapshot.data ?? <Category>[];
            if (categories.isEmpty) {
              return const Center(child: Text('No categories found.'));
            }
            return GridView.count(
              crossAxisCount: 4,
              padding: const EdgeInsets.all(12),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
              children: categories
                  .map(
                    (category) => _CategoryCard(
                      category: category,
                      onTap: () => _openCategory(category),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                category.thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.restaurant_menu, size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                category.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
