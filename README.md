# CalorieAI

AI-powered calorie counter and nutrition tracker built with Flutter. Scan food with your camera, search a nutrition database, and track meals, water, and macros — all without requiring sign-in.

## Features

- **AI Calorie Scan** — take a photo and get calories, protein, carbs, and fat via Firebase AI (Gemini)
- **Food Search** — look up foods and log servings with the [FatSecret Platform API](https://platform.fatsecret.com/)
- **Dashboard** — daily calorie goal, macro breakdown, and weekly chart
- **Meal History** — filter by day, week, or month
- **Analytics** — trends and nutrition insights
- **Water Tracker** — log daily water intake
- **Profile** — goals, activity level, and preferences
- **Guest mode** — no login required; data stored locally on device
- **Cross-platform** — Android, Web, and Windows (iOS/desktop configs can be added via FlutterFire)

## Tech Stack

| Layer | Technology |
|-------|------------|
| UI | Flutter, Material 3, sage green theme |
| State | Riverpod |
| Routing | Go Router |
| AI vision | Firebase AI Logic (Gemini) |
| Food database | FatSecret Platform API |
| Local storage | SharedPreferences |
| Backend (optional) | Supabase (edge functions, cloud sync) |
| Charts | fl_chart |

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.12+
- Dart 3.12+
- For Android: Android SDK (compileSdk 36)
- For Firebase AI: a Firebase project with AI Logic and Anonymous Auth enabled
- For food search: FatSecret API credentials

### 1. Clone and install

```bash
git clone https://github.com/YOUR_USERNAME/p023.git
cd p023
flutter pub get
```

### 2. Environment variables

Copy the example env file and fill in your values:

```bash
cp .env.example .env
```

```env
# Optional — Supabase proxy for FatSecret in production
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key

# FatSecret food search
FATSECRET_CLIENT_ID=your_fatsecret_client_id
FATSECRET_CLIENT_SECRET=your_fatsecret_client_secret
```

> **Never commit `.env`** — it is listed in `.gitignore`.

### 3. Firebase setup (AI scan)

Firebase is required for camera-based calorie detection.

1. Create a Firebase project or use an existing one
2. Enable **Firebase AI Logic** and **Anonymous Authentication**
3. Configure FlutterFire:

```bash
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure
```

4. Run `npx -y firebase-tools@latest init ailogic` to provision AI Logic

See [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for full details.

### 4. FatSecret setup (food search)

1. Register at [FatSecret Platform](https://platform.fatsecret.com/my-account/api-key)
2. Create an OAuth 2.0 app and add credentials to `.env`
3. Whitelist your IP in the FatSecret developer dashboard

See [FATSECRET_SETUP.md](FATSECRET_SETUP.md) for IP whitelisting and the Supabase proxy option.

### 5. Run the app

```bash
flutter run
```

**Web note:** `web/index.html` includes Cropper.js (required for image cropping) and `bundle.js` (required by Supabase passkeys on web). Do a full restart after changing `index.html`.

### Build Android APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Project Structure

```
lib/
├── core/           # Config, theme, errors, services
├── data/           # Repositories, datasources, models
├── domain/         # Entities and repository interfaces
├── features/       # UI screens and providers by feature
│   ├── camera/     # AI food scan
│   ├── food_search/# FatSecret search
│   ├── dashboard/
│   ├── meals/
│   ├── analytics/
│   ├── water/
│   └── profile/
├── routes/         # Go Router configuration
└── shared/         # Providers and reusable widgets

supabase/
├── functions/      # Edge functions (fatsecret, analyze-food)
└── schema.sql      # Optional cloud database schema
```

## Optional: Supabase Backend

Supabase is **not required** for local guest mode. Use it if you want:

- FatSecret API proxy (recommended for production mobile)
- Cloud sync and multi-device storage

See [supabase/BACKEND_SETUP.md](supabase/BACKEND_SETUP.md).

## Testing

```bash
flutter test
flutter analyze
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `firebase_auth/configuration-not-found` | Enable **Anonymous** sign-in in Firebase Console → Authentication |
| `Cropper is not a constructor` (web) | Full restart after `web/index.html` changes; Cropper.js must load |
| FatSecret `Invalid IP address` | Whitelist your IP at [FatSecret API keys](https://platform.fatsecret.com/my-account/api-key) |
| AI scan unavailable | Confirm Firebase AI Logic + Anonymous Auth are enabled |

## Documentation

- [Firebase AI setup](FIREBASE_SETUP.md)
- [FatSecret API setup](FATSECRET_SETUP.md)
- [Supabase backend setup](supabase/BACKEND_SETUP.md)

## License

This project is for educational and personal use. Third-party services (Firebase, FatSecret, Supabase) are subject to their own terms and pricing.
