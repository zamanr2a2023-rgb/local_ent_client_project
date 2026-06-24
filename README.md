# local_transport

Internal Transport App

## Getting Started

### Android flavors and Firebase projects

- `dev` Android flavor -> Firebase project `local-transport-482015` (`local-transport-dev`)
- `prod` Android flavor -> Firebase project `local-transport-prod`
- Android package ids:
  - `dev`: `com.localtransport.app.dev`
  - `prod`: `com.localtransport.app`

O runtime Android passa agora a ler o flavor nativo (`BuildConfig.FLAVOR`) durante o arranque.
`--flavor dev|prod` continua a ser o switch canónico, mas a app já não depende de `FLAVOR`
estar disponível em Dart para escolher o projeto Firebase correto.

### Environment configuration (required)

`lib/app/config/environment_config.dart` reads compile-time defines via `String.fromEnvironment`.
Provide the Google Maps API key with a Dart define:

- `flutter run --flavor dev --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build apk --flavor dev --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build apk --flavor prod --dart-define=GOOGLE_MAPS_API_KEY=your_key`
- `flutter build appbundle --flavor prod --dart-define=GOOGLE_MAPS_API_KEY=your_key`

The Dart define is preferred. On Android and iOS, Dart also falls back to the
native Maps key configured for the selected flavor, so Places autocomplete uses
the same key as the map SDK during local runs.

In VS Code, add the same argument in `.vscode/launch.json`:

```json
"args": ["--flavor", "dev", "--dart-define=GOOGLE_MAPS_API_KEY=your_key"]
```

You can also use a define file (Flutter 3.7+):

- `flutter run --flavor dev --dart-define-from-file=path/to/defines.dev.json`
- `flutter run --flavor prod --dart-define-from-file=path/to/defines.prod.json`

### Android release signing

- Local signing config lives in `android/key.properties` and is intentionally gitignored.
- Use `android/key.properties.example` as the template contract.
- The generated local keystore path is `android/keystores/local-transport-upload.jks`.

### Firebase App Distribution CI

The workflow `.github/workflows/android-app-distribution.yml`:

- distributes `dev` automatically on pushes to `main`;
- supports manual `dev` or `prod` distribution via `workflow_dispatch`;
- uploads a signed release APK to Firebase App Distribution;
- publishes a GitHub Release on automatic `main` runs so the APK is downloadable from Releases;
- creates a new versioned GitHub Release when `pubspec.yaml` app version changes;
- otherwise updates the rolling `android-dev-main-latest` GitHub Release with the newest APK from `main`;
- can trigger Firebase automated tests when `FIREBASE_TEST_DEVICES_DEV|PROD` repo variables are configured.

GitHub Release naming:

- versioned tag: `android-<flavor>-v<pubspec version>`
- rolling tag for unchanged `main` version: `android-dev-main-latest`
- rolling APK asset: `local-transport-dev-main-latest.apk`

Required GitHub secrets:

- `ANDROID_UPLOAD_KEYSTORE_BASE64`
- `ANDROID_UPLOAD_STORE_PASSWORD`
- `ANDROID_UPLOAD_KEY_ALIAS`
- `ANDROID_UPLOAD_KEY_PASSWORD`
- `FIREBASE_APPDIST_SERVICE_ACCOUNT_DEV`
- `FIREBASE_APPDIST_SERVICE_ACCOUNT_PROD`
- `GOOGLE_MAPS_API_KEY_DEV`
- `GOOGLE_MAPS_API_KEY_PROD`

Required GitHub Actions permission:

- `contents: write` for the GitHub Release publishing job only.

Optional GitHub variables:

- `FIREBASE_APPDIST_GROUPS_DEV`
- `FIREBASE_APPDIST_GROUPS_PROD`
- `FIREBASE_TEST_DEVICES_DEV`
- `FIREBASE_TEST_DEVICES_PROD`

### Firebase backend deploy CI

The workflow `.github/workflows/firebase-backend-deploy.yml`:

- deploys `dev` automatically on pushes to `main` when backend files change;
- supports manual `dev` or `prod` deploy via `workflow_dispatch`;
- deploys Firestore rules + indexes, Realtime Database rules, Storage rules, and Cloud Functions;
- enforces Artifact Registry cleanup policies for the two active Functions regions.

Required GitHub secrets:

- `FIREBASE_BACKEND_SERVICE_ACCOUNT_DEV`
- `FIREBASE_BACKEND_SERVICE_ACCOUNT_PROD`

### Observability

- `firebase_analytics` regista login e `screen_view` em builds `release/profile`.
- `firebase_crashlytics` captura erros fatais/não fatais em builds `release/profile`.
- Em `kDebugMode`, a recolha fica desativada para evitar ruído operacional.

### QA test users (local login)

- Full account list and setup: `docs/ops/local_seed_users.md`
- Dev cloud seed (requires service account JSON at `functions/secrets/firebase-service-account.json`):

  ```powershell
  .\scripts\seed_dev_users.ps1
  ```

- Example client login after seed: `cliente1.qa@localtransport.test` / `Cliente123!@#`

### Admin bootstrap seed

- Script seguro e não destrutivo: `npm --prefix functions run seed:admin`
- Variáveis opcionais:
  - `FIREBASE_PROJECT_ID`
  - `FIREBASE_DATABASE_URL`
  - `ADMIN_EMAIL`
  - `ADMIN_PASSWORD`
  - `ADMIN_NAME`
  - `ADMIN_PHONE`
- Sem `ADMIN_EMAIL`, o bootstrap usa `admin@admin.com`.
- Sem `ADMIN_PASSWORD`, o script gera uma password forte apenas quando o utilizador ainda não existe e imprime-a no terminal.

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
