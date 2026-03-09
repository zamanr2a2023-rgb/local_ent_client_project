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

### App Check debug setup (forgot password / callables publicas)

- O fluxo `Esqueci-me da palavra-passe` continua protegido por App Check em todos os ambientes.
- Em builds debug, a app usa o debug provider automaticamente.
- Android:
  - inicia a app em debug;
  - lê o token App Check nos logs (`adb logcat` / output do `flutter run`);
  - regista o token em `Firebase Console > App Check > Manage debug tokens`;
  - volta a testar o fluxo.
- iOS:
  - corre a app com um esquema debug (`Runner`, `dev` ou `prod`);
  - o esquema passa `-FIRDebugEnabled`, para o token App Check aparecer na consola do Xcode;
  - copia o token, regista-o em `Firebase Console > App Check > Manage debug tokens` e repete o teste.
- Sem token debug registado, callables protegidos por App Check devem falhar com erro genérico na UI; a app não faz fallback de sucesso.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
