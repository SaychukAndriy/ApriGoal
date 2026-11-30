# 🍑 ApriGoal

**A Flutter fitness & nutrition app with an AI assistant (Apri) built on Google Gemini.**
My diploma project: food logging with a Ukrainian food database, goals, progress charts and a
daily AI "Vision of the Day" with personal recommendations.

*Фітнес-додаток на Flutter з AI-помічником Apri (Gemini): щоденник харчування з українською базою
продуктів, цілі, прогрес і щоденна «Візія Дня» з персональними порадами. Дипломний проєкт.*

## Demo

https://github.com/SaychukAndriy/ApriGoal/raw/main/docs/demo.mp4

▶️ [Watch the demo video (docs/demo.mp4)](docs/demo.mp4)

## Features

- **Apri, the AI assistant** (Gemini 2.5 Flash): chat with voice input, daily "Vision of the Day"
  built from the user's goals, meals and progress, Ukrainian date parsing ("завтра", "у п'ятницю").
- **Nutrition diary**: food search over a built-in **Ukrainian food database (~550 foods and dishes)**
  plus USDA FoodData Central, barcode scanner, manual entry, custom dishes with auto-calculated macros.
- **Goals & progress**: goal creation, charts with `fl_chart`, streaks, reminders via local notifications.
- **Onboarding & auth**: Firebase Auth (email + Google Sign-In), email verification, password reset,
  a guided setup that calculates calorie and macro targets.
- **Localization**: Ukrainian and English (`flutter gen-l10n`).

## Tech stack

Flutter / Dart · BLoC (`flutter_bloc`) · `go_router` · Firebase Auth + Cloud Firestore ·
`google_generative_ai` (Gemini) · `speech_to_text` · `mobile_scanner` · `fl_chart`

Feature-first structure: `lib/features/<feature>/{bloc,models,repository,screens}`, with shared code in `lib/core`.

```
lib/
├── core/            # theme, widgets, notifications, constants
├── features/
│   ├── ai/          # Gemini helpers, date parsing
│   ├── auth/        # sign-in, verification, password reset
│   ├── dashboard/
│   ├── goals/
│   ├── nutrition/   # diary, food search, custom dishes
│   ├── onboarding/
│   ├── profile/
│   ├── progress/
│   ├── recipes/     # UA food database, USDA client, barcode scanner
│   └── vision/      # Apri chat + Vision of the Day
└── l10n/
```

## Run locally

1. Install Flutter (Dart SDK ^3.11).
2. Connect your own Firebase project (config files are not committed):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. Run with your Gemini API key (get one at [Google AI Studio](https://aistudio.google.com/apikey)):
   ```bash
   flutter pub get
   flutter run --dart-define=GEMINI_API_KEY=your_key
   ```
   Optional: `--dart-define=USDA_API_KEY=your_key` (falls back to USDA's public `DEMO_KEY`).

No API keys are stored in this repository: they are passed at build time with `--dart-define`.

## Related

The Ukrainian food database from this app is also published as an MCP server for Claude:
[ua-food-mcp](https://github.com/SaychukAndriy/ua-food-mcp).

## Author

Andrii Saychuk · [GitHub](https://github.com/SaychukAndriy)
