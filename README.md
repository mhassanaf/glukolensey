# GlukoLens

GlukoLens is a Flutter prototype entered in the Software Development division of GEMASTIK XIX 2026. It estimates sugar and other nutritional values from meal photos and records them in a daily log. The estimates are for demonstration purposes and should not guide medical decisions.

## What the prototype includes

- Meal-photo capture and nutrient estimates.
- Daily nutrition dashboard and meal history.
- Supabase authentication and persistence.
- Habit tracking and educational content.

## Run locally

Use Flutter with Dart 3.11.5 or a compatible Dart 3 release.

```bash
flutter pub get
flutter run
```

For a local meal-scanner test, use your own restricted development key with `flutter run --dart-define=GEMINI_API_KEY=YOUR_DEVELOPMENT_KEY`. Keep this key out of version control. Route AI requests through a server you control before distributing a build.

For an independent Supabase environment, configure the URL and publishable client key in [the Supabase service](lib/services/supabase_service.dart), then review the [database setup](supabase_migration.sql) and [habit tracking migration](habit_builder_migration.sql) before applying them to a new test project.

See the [functional specification](docs/Kebutuhan_Fungsional_GlukoLens.md) for the project scope.
