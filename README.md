# local_transport

Internal Transport App

## Getting Started

### Environment configuration (required)

`lib/app/config/env.dart` reads compile-time defines via `String.fromEnvironment`.
Provide the Google Maps API key with a Dart define:

- `flutter run --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build apk --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build ios --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build web --dart-define=GOOGLE_MAPS_API_KEY=your_key`

In VS Code, add the same argument in `.vscode/launch.json`:

```json
"args": ["--dart-define=GOOGLE_MAPS_API_KEY=your_key"]
```

You can also use a define file (Flutter 3.7+):

- `flutter run --dart-define-from-file=path/to/defines.json`

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
