import 'package:flutter/material.dart';

import '../models/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  final Widget? trailing;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Image.network(
              meal.thumbnail,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.restaurant, size: 32),
            ),
          ),
        ),
        title: Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: meal.area.trim().isEmpty
            ? null
            : Text(meal.area, style: theme.textTheme.bodySmall),
        trailing: trailing ?? const Icon(Icons.chevron_right),
      ),
    );
  }
}
