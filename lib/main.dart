import 'package:flutter/material.dart';

import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'services/favorites_storage.dart';
import 'services/meal_api.dart';

const String appName = 'food recipe';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favoritesStorage = await FavoritesStorage.create();
  final mealApi = MealApi();
  runApp(RecipeNestApp(storage: favoritesStorage, api: mealApi));
}

class RecipeNestApp extends StatelessWidget {
  final FavoritesStorage storage;
  final MealApi api;

  const RecipeNestApp({super.key, required this.storage, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD95D39),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
        cardTheme: const CardThemeData(elevation: 1),
      ),
      home: MainShell(storage: storage, api: api),
    );
  }
}

class MainShell extends StatefulWidget {
  final FavoritesStorage storage;
  final MealApi api;

  const MainShell({super.key, required this.storage, required this.api});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final GlobalKey<FavoritesScreenState> _favoritesKey =
      GlobalKey<FavoritesScreenState>();

  late final List<Widget> _tabs = [
    HomeScreen(api: widget.api, storage: widget.storage),
    SearchScreen(api: widget.api, storage: widget.storage),
    FavoritesScreen(
      key: _favoritesKey,
      storage: widget.storage,
      api: widget.api,
    ),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    if (index == 2) _favoritesKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
