# CalorieAI — Firebase AI Setup

AI calorie detection uses **Firebase AI Logic** (Gemini) — no API keys in the app.

## Project

- **Project ID:** `calorieai-p023`
- **Console:** https://console.firebase.google.com/project/calorieai-p023

Firebase AI Logic and Anonymous Auth are already enabled for this project.

## Already configured in this repo

- `lib/firebase_options.dart` — FlutterFire config (Android + Web)
- `android/app/google-services.json` — Android Firebase config
- `.firebaserc` — Firebase CLI project link
- Anonymous sign-in — required by Firebase AI Logic

## If you clone on a new machine

1. Install Firebase CLI: `npm install -g firebase-tools`
2. Login: `npx -y firebase-tools@latest login`
3. Regenerate Flutter config (optional):
   ```bash
   dart pub global activate flutterfire_cli
   dart pub global run flutterfire_cli:flutterfire configure --project=calorieai-p023 --platforms=android,web --yes
   ```

## Enable AI on a different Firebase project

```bash
npx -y firebase-tools@latest use YOUR_PROJECT_ID
npx -y firebase-tools@latest apps:create WEB "CalorieAI Web"
npx -y firebase-tools@latest init ailogic
dart pub global run flutterfire_cli:flutterfire configure --project=YOUR_PROJECT_ID --platforms=android,web --yes
```

Enable **Anonymous** sign-in in Firebase Console → Authentication → Sign-in method.

## Android Gradle

The Google Services plugin is applied in:

- `android/settings.gradle.kts`
- `android/app/build.gradle.kts`

## Production (recommended)

1. **App Check** — protect your Gemini quota: https://firebase.google.com/docs/app-check
2. **Billing** — free tier works for prototyping; upgrade for higher usage

## How it works

1. User takes a food photo in the app
2. App signs in anonymously via Firebase Auth
3. Image is sent to Gemini via `firebase_ai` SDK
4. Structured JSON returns food names, calories, and macros
5. User reviews and saves the meal locally
