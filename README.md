# ecommerce_app

Demo e-commerce **Flutter** app: **Firebase Auth + Cloud Firestore** for users, cart, orders, addresses, and related data; **Fake Store** HTTP API as the primary product catalog for browsing.

## Project structure

This folder is the Flutter app root (`pubspec.yaml` lives here). Shared layers are **in-repo** under `lib/` (no separate Pub path packages).

```
ecommerce_app/
├── android/, ios/              # Platform projects
├── assets/images/, assets/icons/
├── scripts/                    # e.g. release APK helper
├── test/
├── lib/
│   ├── main.dart               # Firebase init, first auth tick, ProviderScope
│   ├── app.dart                # AppProviders + MaterialApp.router (go_router)
│   ├── router.dart             # Routes, auth redirect, routerProvider (Riverpod)
│   ├── core/                   # Theme, tokens (export: package:ecommerce_app/core/core.dart)
│   ├── auth/                   # Auth helpers/widgets (package:ecommerce_app/auth/…)
│   ├── firebase/               # Firebase-facing utilities
│   ├── ui_kit/                 # Shared UI components
│   ├── features/               # Screens by flow
│   │   ├── splash/, onboarding/, auth/
│   │   ├── home/, products/
│   │   ├── checkout/           # Cart + checkout UI; /cart and /checkout both map here
│   │   └── orders/, profile/, wishlist/
│   ├── data/
│   │   ├── datasources/, models/, repositories/
│   │   ├── providers/
│   │   │   ├── app_providers.dart    # MultiProvider: repos + ChangeNotifiers
│   │   │   └── catalog_providers.dart # Riverpod: Fake Store catalog slices
│   │   └── … (seed, mock)
│   ├── controllers/            # ChangeNotifier controllers (cart, products, …)
│   ├── services/               # LocalStorageService, GoRouterRefreshStream, …
│   ├── widgets/
│   └── examples/
└── firebase.json
```

## App flow

1. **Startup** (`main.dart`): Initialize Firebase, optionally set auth persistence on web, **await the first** `authStateChanges` emission so `currentUser` is stable, then `runApp(const ProviderScope(child: EcommerceApp()))`.

2. **Shell** (`app.dart`): `AppProviders` wraps the tree (`provider` / `MultiProvider` for repositories and controllers). `MaterialApp.router` uses `ref.watch(routerProvider)` for `go_router`.

3. **Navigation guard** (`router.dart`): `GoRouter` starts at **`/splash`**. A **refreshListenable** tied to Firebase auth rebuilds routes when login state changes.
   - If there is **no user** and the location is **not** a public route (`/splash`, `/login`, `/auth-example`), redirect to **`/login`**.
   - If there **is** a user and the location is **`/login`**, redirect to **`/splash`** so the splash bootstrap runs again.

4. **Splash** (`features/splash`): If not signed in → **`/login`**. If signed in → read **`LocalStorageService.isNewUser()`**: new users → **`/get-started`**, else **`/home`**.

5. **Onboarding** (`features/onboarding`): “Get started” marks the profile as not new (shared preferences) and navigates to **`/home`**.

Typical **routes** (see `lib/router.dart` for the full list): `/splash`, `/login`, `/auth-example`, `/get-started`, `/home`, `/products`, `/products/:id`, `/cart` and `/checkout` (same checkout screen), `/order-success`, `/orders`, `/profile`, `/wishlist`.

## Architecture notes

| Area | Role |
|------|------|
| **go_router** | Declarative routes; `routerProvider` is a Riverpod `Provider<GoRouter>`. |
| **flutter_riverpod** | `ProviderScope`, router, and **`catalog_providers.dart`** (Fake Store categories, featured rows, recently viewed, etc.). Screens often mix `ConsumerWidget` / `ConsumerStatefulWidget` for catalog reads. |
| **provider** | **`AppProviders`**: registers repositories, global `ChangeNotifier` controllers, and **user-scoped** `ChangeNotifierProxyProvider`s (cart, wishlist, orders, addresses, notifications) keyed off `FirebaseAuth` user. |
| **Catalog data** | **Fake Store** (`FakeStoreProductRepository`, HTTP) drives most browse/search UI. **`ProductRepository`** also reads a Firestore `products` collection for paginated / admin-style product lists used by controllers. |
| **User data** | Firestore (and Auth) via repositories in `lib/data/repositories/` — cart, orders, and profile-related paths as wired in app code and your Firebase console. |

**Theming:** `AppTheme.lightTheme` / `darkTheme` from `lib/core`, `ThemeMode.system`.

## Prerequisites

- **Flutter** with Dart **^3.9.2** (see `pubspec.yaml`).
- No sibling `packages/` checkout required — everything needed for imports is under **`lib/`** as `package:ecommerce_app/...`.
- Optional: **Firebase CLI** / **FlutterFire** for `flutterfire configure` if you replace the bundled Firebase config files.

## Setup

1. From **this directory**:

   ```bash
   cd path/to/ecommerce_app
   flutter pub get
   ```

2. **Firebase:** sample `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist` are included. For your own project, run `flutterfire configure` and enable **Authentication** (e.g. email/password) and **Cloud Firestore** as used by the app.

3. **Platforms:** **Android** and **iOS** targets are in the repo. **`main.dart`** sets Firebase auth persistence for web; add a `web/` target with `flutter create . --platforms=web` if you need to run in the browser.

4. First-time **iOS:** `cd ios && pod install`

5. Check tooling: `flutter doctor`

## Run

```bash
flutter run
```

Use `-d <device_id>` to pick a device.

## Build release APK

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`. Optional: `./scripts/build_prod_apk.sh` (split ABIs, obfuscation — see script header).

## Tests

```bash
flutter test
```
