import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class MealDetailScreen extends StatefulWidget {
  final MealApi api;
  final FavoritesStorage storage;
  final Meal meal;

  const MealDetailScreen({
    super.key,
    required this.api,
    required this.storage,
    required this.meal,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? _meal;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;
    if (!widget.meal.hasDetails) _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await widget.api.fetchMealDetail(widget.meal.id);
      if (!mounted) return;
      if (detail == null) {
        setState(() => _error = 'Recipe not found.');
      } else {
        setState(() => _meal = detail);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleFavorite() async {
    var current = _meal;
    if (current == null) return;
    if (!current.hasDetails) {
      await _loadDetail();
      current = _meal;
      if (current == null || !current.hasDetails) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Recipe details still loading — try again.'),
            ),
          );
        }
        return;
      }
    }
    await widget.storage.toggle(current);
    if (!mounted) return;
    setState(() {});
    final saved = widget.storage.isFavorite(current.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'Added to favorites' : 'Removed from favorites'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe'),
        actions: [
          if (meal != null)
            IconButton(
              tooltip: widget.storage.isFavorite(meal.id)
                  ? 'Remove from favorites'
                  : 'Save to favorites',
              onPressed: _loading ? null : _toggleFavorite,
              icon: Icon(
                widget.storage.isFavorite(meal.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: widget.storage.isFavorite(meal.id)
                    ? theme.colorScheme.primary
                    : null,
              ),
            ),
        ],
      ),
      body: _buildBody(theme, meal),
    );
  }

  Widget _buildBody(ThemeData theme, Meal? meal) {
    if (meal == null || (_loading && !meal.hasDetails)) {
      return const LoadingView(message: 'Loading recipe...');
    }
    if (_error != null && !meal.hasDetails) {
      return ErrorView(message: _error!, onRetry: _loadDetail);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Image.network(
          meal.thumbnail,
          height: 240,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 240,
            color: theme.colorScheme.surfaceContainerHighest,
            child: const Icon(Icons.restaurant, size: 64),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (meal.category.trim().isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.category, size: 18),
                      label: Text(meal.category),
                    ),
                  if (meal.area.trim().isNotEmpty)
                    Chip(
                      avatar: const Icon(Icons.public, size: 18),
                      label: Text(meal.area),
                    ),
                ],
              ),
              if (_loading) ...[
                const SizedBox(height: 16),
                const LoadingView(message: 'Loading ingredients...'),
              ],
              const SizedBox(height: 20),
              Text('Ingredients', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (meal.ingredients.isEmpty)
                Text(
                  'No ingredient details available.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                )
              else
                ...meal.ingredients.map(
                  (ingredient) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.check_circle_outline, size: 20),
                    title: Text(ingredient),
                  ),
                ),
              const SizedBox(height: 20),
              Text('Instructions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SelectableText(
                meal.instructions.trim().isEmpty
                    ? 'Instructions are not available for this recipe.'
                    : meal.instructions,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
