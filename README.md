# MoviePedia

MoviePedia is a Flutter movie discovery application powered by **The Movie Database (TMDB) REST API v3**, targeting **Android** and **iOS**.

## Architecture

Feature-First Clean Architecture under `lib/`:

- `core/` — API config, Dio client/service, error handling, theme (Dark primary), GoRouter navigation, local & secure storage, formatters, Riverpod providers
- `data/` — TMDB JSON models, remote datasource, repository contract & implementation
- `features/` — Splash, Home, Search/Explore, Movie Detail, Cast & Crew / Person Profile, Trailer (YouTube Player), Watchlist, Genres, Profile & About
- `shared/` — Reusable poster cards, shimmer skeletons, state views, MoviePedia logo, TMDB attribution badge

## TMDB API Token Configuration

Never hardcode your TMDB Read Access Token (Bearer Token) in source code.

### Option 1: `--dart-define` (Recommended)

```bash
flutter run --dart-define=TMDB_BEARER_TOKEN=YOUR_TMDB_V4_READ_ACCESS_TOKEN
```

### Option 2: `--dart-define-from-file`

Copy `.env.example.json` to `.env.json` (already ignored by `.gitignore`), insert your token, then run:

```bash
flutter run --dart-define-from-file=.env.json
```

### Option 3: In-App Secure Configuration

Open **Profile → TMDB API Bearer Token** inside the app to save your token securely on-device via `FlutterSecureStorage`.

## Build & Verify

```bash
flutter pub get
flutter analyze
flutter test
```

## TMDB Attribution

This product uses the TMDB API but is not endorsed or certified by TMDB.
