# ecommerce_app

Demo e-commerce **Flutter** app: **Firebase Auth + Cloud Firestore** for users, cart, orders, addresses, and related data; **Fake Store** HTTP API as the primary product catalog for browsing.

## Firebase is required

This app **always** initializes Firebase at startup (`Firebase.initializeApp` in `lib/main.dart`) and blocks on the first auth state before showing UI. Navigation and most user data assume **Firebase Authentication** and **Cloud Firestore**. There is **no** offline or “skip Firebase” mode.

- **To run the app:** you need a **working Firebase project** whose Android/iOS (and web, if used) apps match the checked-in config, or you must run **`flutterfire configure`** and replace `lib/firebase_options.dart` plus platform files so they point to **your** project.
- **Enable** in the Firebase console what the app uses (at minimum **Authentication** — e.g. email/password — and **Firestore**, with rules that allow your test users as intended).
- If Firebase init fails (missing/wrong config, disabled APIs, or network), the app **will not start** correctly.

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
- A **Firebase project** wired to this app (see **Setup**). **Firebase is not optional.**
- No sibling `packages/` checkout required — everything needed for imports is under **`lib/`** as `package:ecommerce_app/...`.
- **Firebase CLI** and **FlutterFire CLI** (`dart pub global activate flutterfire_cli`) when you need to **create or refresh** Firebase config (`flutterfire configure`) for your own project or new platforms.

## Setup

1. From **this directory**:

   ```bash
   cd path/to/ecommerce_app
   flutter pub get
   ```

2. **Firebase (required):** The repo includes sample `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist`. They must correspond to a **live** Firebase project where **Auth** and **Firestore** are enabled; otherwise **implement your own**: install FlutterFire, run `flutterfire configure` from this directory, and turn on the same products in the [Firebase console](https://console.firebase.google.com/). Without valid Firebase configuration, **builds may succeed but the app will fail at runtime** during startup.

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
