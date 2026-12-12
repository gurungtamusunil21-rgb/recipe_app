import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final MealApi api;
  final FavoritesStorage storage;
  const SearchScreen({super.key, required this.api, required this.storage});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<Meal>? _results;
  bool _loading = false;
  String? _error;
  bool _hasSearched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _results = null;
        _error = null;
        _loading = false;
        _hasSearched = false;
      });
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _runSearch(query),
    );
  }

  Future<void> _runSearch(String query) async {
    setState(() {
      _loading = true;
      _error = null;
      _hasSearched = true;
    });
    try {
      final results = await widget.api.searchMeals(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onChanged: _onTextChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _debounce?.cancel();
                if (value.trim().isNotEmpty) _runSearch(value.trim());
              },
              decoration: InputDecoration(
                hintText: 'Type a meal name, e.g. chicken',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _onTextChanged('');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildBody(theme)),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) return const LoadingView(message: 'Searching...');
    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () => _runSearch(_controller.text.trim()),
      );
    }
    if (!_hasSearched || _results == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            const Text('Search TheMealDB by meal name.'),
          ],
        ),
      );
    }
    final results = _results!;
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.no_food, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text('No meals found for "${_controller.text.trim()}".'),
            const SizedBox(height: 4),
            const Text('Try another word, e.g. "beef" or "pasta".'),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final meal = results[index];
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
  }
}
