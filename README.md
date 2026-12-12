# Glamourous Food Recipe

A cross-platform Flutter recipe application that uses [TheMealDB](https://www.themealdb.com/) to browse categories, discover meals, search recipes, view ingredients and instructions, and save favorite recipes locally.

## Features

- Browse recipe categories
- Open random meals
- Search meals by name
- View meal details, ingredients, and cooking instructions
- Save and remove favorite meals
- Persistent local favorites using `shared_preferences`
- Responsive Material 3 interface
- Supports Android, iOS, web, Windows, macOS, and Linux

## Screenshots

| Home | Search |
|---|---|
| ![Home screen](docs/screenshots/home.png) | ![Search screen](docs/screenshots/search.png) |

| Favorites | Meal List |
|---|---|
| ![Favorites screen](docs/screenshots/favorites.png) | ![Meal list screen](docs/screenshots/meal-list.png) |

| Recipe Detail |
|---|
| ![Recipe detail screen](docs/screenshots/recipe-detail.png) |

## Built With

- Flutter and Dart
- TheMealDB REST API
- `http` for network requests
- `shared_preferences` for local favorites
- `url_launcher` for external recipe links
- Material 3

## Getting Started

### Prerequisites

- Flutter SDK
- A supported browser or device/emulator

### Installation

```bash
git clone https://github.com/gurungtamusunil21-rgb/recipe_app.git
cd recipe_app
flutter pub get
```

### Run the App

```bash
flutter run
```

To run directly in Chrome:

```bash
flutter run -d chrome
```

To serve it on a local web server:

```bash
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080
```

Open `http://127.0.0.1:8080`.

## Testing

```bash
flutter test
flutter analyze
```

## API

Recipe data is provided by [TheMealDB](https://www.themealdb.com/api.php). An internet connection is required to load categories and recipe details.

## Author

Gurung Sunil
