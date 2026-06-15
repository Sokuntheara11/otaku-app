# Otaku — Flutter Anime Tracker

A Flutter port of the Otaku web app. Browse top & seasonal anime, search the
entire MyAnimeList catalog, view details + trailers, and save favorites
locally. Powered by the free [Jikan API](https://jikan.moe).

## Features
- 🏠 Home — trending hero, top anime, current season
- 🔎 Search — debounced search against MyAnimeList
- ❤️ Favorites — saved with `shared_preferences` (offline)
- 🎬 Detail — synopsis, stats, YouTube trailer link
- 🌙 Light / Dark — purple-soaked dark mode
- ✨ Glassmorphism cards + bottom navigation

## Getting Started
```bash
flutter pub get
flutter run
```

Requires Flutter 3.19+.

## Project Structure
```
lib/
├── main.dart
├── core/theme/        # ThemeData light & dark
├── models/            # Anime model
├── services/          # JikanService (REST client)
├── providers/         # ThemeProvider, FavoritesProvider
├── screens/           # Splash, Main, Home, Search, Favorites, About, Detail
└── widgets/           # AnimeCard, GlassContainer, SectionTitle
```

## API
Uses **Jikan v4** — `https://api.jikan.moe/v4`
- `/top/anime` · `/seasons/now` · `/anime?q=` · `/anime/{id}/full`

No API key required. Rate limit: 3 req/sec, 60/min.
