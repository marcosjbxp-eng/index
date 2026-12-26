# Blast APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + apktool 2.11.1 (static only, APK never executed).
**File:** `Blast.apk` (46.7 MiB) · sha256 `995446e678d44f36d9492956c34ac4cda938e593aba56595b2bddf861b030d03`.

All facts below are static observations of the shipped APK's manifest, DEX classes, decoded resources, and Hermes JS bundle strings. Runtime behaviour was not observed.

## 1. Identity

| Field | Value |
|---|---|
| Package | `com.madmustachecompany.workoutapp` |
| App label | **Blast** |
| Version name | 4.12.0 |
| Version code | 168,300,132 |
| min SDK / target SDK | 26 / 36 |
| compileSdk | (Android 17 codename) |
| JS engine | **Hermes** (bytecode version 98) |
| Framework | **React Native** with **New Architecture** (Fabric + TurboModules + Codegen), **not** Expo |
| Main RN component | `MyWorkoutApp` |
| Developer | Mad Mustache Company |

### Heritage note
The decoded `strings.xml` holds `project_id=strong-as`, `google_storage_bucket=strong-as.appspot.com`, and a GCM sender id `190991156195`. The Hermes bundle is peppered with exercise identifiers like `Strong_lying_leg_curl`, `Strong_seated_leg_curl`, `getstrong.fit/…` deep-link paths. Mad Mustache Company's long-running Android product is **Strong Workout Tracker**. The package id, Firebase project and backend identity match Strong; the current display label is Blast. The most natural reading is that the shipped APK is a rebrand of (or shares the backend with) Strong under the same codebase.

## 2. Signing

v2 + v3 schemes, v1 absent, v3.1 absent. Both carry the same signer:

- Subject/Issuer: `CN=Android, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
- Serial: `30287383FD71B5CF12C18363B6A4524B7854E8DA`
- Validity: 2021-04-19 → 2051-04-19
- SHA-256 fingerprint: `0a352e01912b966efe68ef187517d7a1b59e02d45c99e95aa0edde0388347d5a`
- SHA-512 digest matches APK (OK)
- **Source Stamp present** — issuer/subject identical to above, an additional cert with serial `BF53FABB0B4E907F8F2A22A1B0E0D77F6DEF1060` (valid 2020–2050)

Both the signing certificate and the source stamp are Google's "CN=Android" — signals of **Google Play App Signing** with a "Play signed" stamp.

## 3. App integrity / anti-tamper

The manifest declares the Application class as **`com.pairip.application.Application`** (not the dev's `MainApplication` directly). That class **extends** `MainApplication` and overrides `attachBaseContext` to call `LicenseClient.checkLicense(context)` *before* `super.attachBaseContext(context)`:

```java
public class Application extends MainApplication {
    @Override protected void attachBaseContext(Context context) {
        LicenseClient.checkLicense(context);
        super.attachBaseContext(context);
    }
}
```

`com.pairip.*` is Google's **PAIRIP** ("Play Automatic Integrity Response / Play App Integrity Protection") wrapping — Play's automatic anti-piracy / anti-tamper system that:

- Verifies the installing source and app integrity on every launch.
- Exposes `LicenseActivity`, `LicenseClient`, `LicenseContentProvider`, `TrialClient`, `TrialStatus`, `RepeatedCheckMetadata`.
- Manifest also requests `com.android.vending.CHECK_LICENSE`.

A side manifest meta-data `com.madmustachecompany.workoutapp.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` is the standard private-permission guard inserted by AndroidX for internally registered receivers.

## 4. Archive layout

- **4 DEX files** (`classes.dex` 6.75 MB, `classes2.dex` 7.39 MB, `classes3.dex` 7.34 MB, `classes4.dex` 2.74 MB) — **20,895 classes**, 2,394 resources.
- **No `.so` native libraries in this APK** — manifest declares `<queries>` and split-type requirements; native libs ship in the per-ABI split APKs.
- `assets/index.android.bundle` — **15.9 MB Hermes bytecode** (version 98). All app logic lives here.
- `assets/mlkit_barcode_models/` — ML Kit barcode detection TFLite models (`barcode_ssd_mobilenet_v1_dmp25_quant.tflite`, `oned_auto_regressor_mobile.tflite`, `oned_feature_extractor_mobile.tflite`).
- `assets/net/time4j/` — time4j timezone data.
- `assets/fonts/` — Material icons, Nunito, Open Sans, Roboto families.
- `assets/dexopt/baseline.prof` — ART baseline profile.

## 5. Permissions (45)

Grouped:

- **Health Connect:** `READ_WEIGHT`, `WRITE_WEIGHT`, `WRITE_EXERCISE`, `WRITE_ACTIVE_CALORIES_BURNED` (narrower than Hevy's set).
- **Networking:** `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`.
- **Notifications / scheduling:** `POST_NOTIFICATIONS`, `WAKE_LOCK`, `SCHEDULE_EXACT_ALARM`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `RECEIVE_BOOT_COMPLETED`, `ACCESS_NOTIFICATION_POLICY`, `BROADCAST_CLOSE_SYSTEM_DIALOGS`.
- **Camera:** `CAMERA` (likely for QR / barcode exercise lookup via ML Kit).
- **Storage:** `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`.
- **Billing / FCM / attribution:** `com.android.vending.BILLING`, `com.android.vending.CHECK_LICENSE`, `BIND_GET_INSTALL_REFERRER_SERVICE`, `com.google.android.c2dm.permission.RECEIVE`, `com.madmustachecompany.workoutapp.permission.C2D_MESSAGE`.
- **Ads SDK (Play):** `com.google.android.gms.permission.AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID`, `READ_GSERVICES`.
- **Private:** `com.madmustachecompany.workoutapp.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
- **Launcher badges (one each for many OEMs):** `sec.android` (Samsung) / `htc.launcher` / `sonyericsson.home` / `sonymobile.home` / `anddoes.launcher` / `majeur.launcher` / `huawei.android.launcher` / `READ_APP_BADGE` / `oppo.launcher` / `me.everything.badger` — this is **ShortcutBadger** style declarations for notification badges.
- **Notifee general:** `VIBRATE`.

## 6. Components (76)

| Kind | Count | From the app | Notes |
|---|---|---|---|
| Activities | 23 + 1 alias | `MainActivity` (launcher, exported), `PermissionsRationaleActivity` | Rest come from OneSignal (NotificationOpened variants + PermissionsActivity), RevenueCat UI (PaywallActivity, CustomerCenterActivity, Amazon proxy, SimulatedStoreError), Google Play Billing proxies, Firebase Auth GenericIdp/Recaptcha, AndroidX Credentials HiddenActivity, Facebook (FacebookActivity, CustomTabMainActivity, CustomTabActivity), Google SignIn, Play Core dialog, Notifee NotificationReceiverActivity, **Pairip LicenseActivity**. |
| Services | 21 | — | app.notifee.core.ForegroundService (type `specialUse`), app.notifee.core.ReceiverService, Firebase Messaging (service + RN-Firebase + headless tasks), Google Measurement, OneSignal Hms + SyncJob, AndroidX WorkManager, Google SignIn Revocation, Room invalidation, ML Kit discovery, Firebase Sessions, Credentials provider holder, CameraX metadata holder, Datatransport backends. |
| Receivers | 17 | — | Notifee (AlarmPermission, NotificationAlarm, BlockState), OneSignal (FCMBroadcast, NotificationDismiss, BootUp, Upgrade), RN Firebase Messaging, Google Measurement, Facebook access-token change, AndroidX WorkManager, Amazon IAP, ProfileInstaller. |
| Providers | 14 | — | Several Init providers: Notifee, RN Firebase Crashlytics, RN Firebase App, AndroidX Startup, ML Kit, Firebase, Sentry (Init + Performance + NdkPreload), Facebook, performance start-time. Two FileProvider authorities: `com.madmustachecompany.workoutapp.rnshare.fileprovider` (via `androidx.core.content.FileProvider` and `cl.json.RNShareFileProvider`), plus `com.facebook.app.FacebookContentProvider873850573275882`. |

**0 widgets** (unlike Hevy).

Deep-link `<data>` elements in the `MainActivity` intent-filter map `blastworkout.app/applink/*` to the app.

## 7. Native (Kotlin/Java) classes authored by the app — 7 of 20,895

Everything else is third-party.

| Class | Role |
|---|---|
| `MainApplication` | RN Application host; `onCreate` just calls `y.a(this)` — the lazy ReactHost init. Wrapped by Pairip's `Application`. |
| `MainActivity` | Thin React Native host. `onCreate` seeds an initial `Xf.b()` animation into `com.zoontek.rnbootsplash` and calls `pg.d.h(this, null, 2, null)`. `b0()` returns the RN component name `"MyWorkoutApp"`. `a0()` returns a `DefaultReactActivityDelegate` with Fabric enabled. |
| `PermissionsRationaleActivity` | A one-screen Health Connect rationale activity that opens a `WebView` loading `https://blastworkout.app/{en\|fr}/privacy-policy`. |
| `BodyMapViewManager` (JS name **`BodyMapView`**) | Custom Fabric ViewManager. Bundles four SVG strings (`maleBodyFront`, `maleBodyBack`, `femaleBodyFront`, `femaleBodyBack`) and a `muscleColors` map. On `setParams`, it reads `gender`, `face`, `primaryMuscles`, `secondaryMuscles`, `primaryMuscleColor`, `secondaryMuscleColor`, `baseMuscleColor` from JS, replaces color placeholders in the SVG for the selected muscles (primary set / secondary set / everything else at base color), caches the rendered SVG by a composite key, and hands it to the view `d` at a fixed size of 212 × 524. This is the muscle highlight diagram the app shows when you log an exercise. |
| `SimpleSvgManager` (JS name **`SimpleSvg`**) | Trivial ViewManager — JS sends `{xml, width, height}`, view renders. |
| `c` | One-field helper (int) — the bootsplash drawable id. |
| `d` | The underlying `ImageView`-backed Android view used by both the `BodyMapView` and `SimpleSvg` managers. |

Blast exposes **no custom JS→native bridge modules** of its own; all business logic runs in Hermes against third-party React Native modules.

## 8. Third-party React Native modules present

Inferred from DEX class inventory; each one is autolinked. All are TurboModules (New Architecture) — classes like `NativeAsyncStorageModuleSpec`, `NativeRNGestureHandlerModuleSpec`, `NativeSafeAreaContextSpec`, `NativeRNBootSplashSpec` confirm codegen specs are shipped.

- **@react-native-async-storage/async-storage** (`com.reactnativecommunity.asyncstorage.AsyncStorageModule`).
- **@react-native-clipboard/clipboard** (`ClipboardModule`).
- **react-native-mmkv** (strings in bundle: `createMMKV`, `createMockMMKV`, `mmkv.default` — Tencent's fast key-value store, likely primary preferences storage).
- **react-native-svg** (`com.horcrux.svg.*`).
- **react-native-gesture-handler** (`com.swmansion.gesturehandler.*`).
- **react-native-reanimated** (`com.swmansion.reanimated.*` — Reanimated 3 in Worklet Runtime mode).
- **react-native-safe-area-context** (`com.th3rdwave.safeareacontext.*`).
- **react-native-vision-camera** (`com.mrousavy.camera.*` with FrameProcessors + Skia bindings — the ML Kit barcode scanner runs through it).
- **Notifee** (`app.notifee.core.*`) — local notifications + foreground service + alarms.
- **react-native-onesignal** (`com.onesignal.*`) — push (coexists with FCM/RN-Firebase).
- **@react-native-firebase** full stack: Analytics, App, Auth, Crashlytics, Messaging (classes `io.invertase.firebase.{analytics,app,auth,crashlytics,messaging}.*`).
- **react-native-purchases** (RevenueCat — `com.revenuecat.purchases.*` + native Paywall Activity + CustomerCenter Activity + Amazon adapter).
- **@sentry/react-native** (`io.sentry.*` + NDK provider).
- **react-native-fbsdk-next** (`com.facebook.login.Login` + `FacebookContentProvider873850573275882`).
- **react-native-bootsplash** (`com.zoontek.rnbootsplash.*`).
- **react-native-localize** (`com.zoontek.rnlocalize.*`).
- **react-native-permissions** (`com.zoontek.rnpermissions.*`).
- **react-native-performance** (`com.oblador.performance.StartTimeProvider`).
- **react-native-skia** (Shopify's — present in Hermes bundle string list).
- **Moti** (animation lib on top of Reanimated — `moti_useMotifyJs9` symbol in bundle).

## 9. Backend and secrets

### Backends found in the Hermes bundle

- `https://blastworkout.app` — primary website. Known paths: `/applink/*` (universal link / app link), `/{en\|fr}/privacy-policy`, `/en/shared/workouts/…` (shared workout viewer), `/{en\|fr}/stripe` (Stripe web paywall).
- `https://link.blastworkout.app` — short-link / deep-link host.
- `https://api.revenuecat.com` — RevenueCat API.
- `https://o1007683.ingest.us.sentry.io` — Sentry ingest (US region).
- `https://rnfirebase.io`, `https://sentry.io` / `docs.sentry.io`, `https://www.revenuecat.com` — docs / SDK references.

No distinct `api.blastworkout.app` host appeared in the strings scan. Business API traffic almost certainly runs through Firebase (Auth tokens, Firestore / Functions / Storage) rather than a classic REST backend — consistent with the heavy `@react-native-firebase` footprint and the `project_id=strong-as` + `storage_bucket=strong-as.appspot.com` resources.

### Keys embedded in resources

From the decoded `res/values/strings.xml` (these are **client-side values**, designed to be present in every installed APK — access control sits in Firebase Security Rules, not here):

| Resource | Value | Nature |
|---|---|---|
| `app_name` | `Blast` | display |
| `facebook_app_id` | `873850573275882` | public id |
| `facebook_client_token` | `c741b15fa7e90a5af90a2726251c3c0d` | public client token |
| `default_web_client_id` | `190991156195-rrcg9lf3drcqmk8s5dlss08iuhrcgmu1.apps.googleusercontent.com` | public OAuth client id |
| `google_app_id` | `1:190991156195:android:2ba1ef18190cd5d56c16d6` | Firebase Android App ID |
| `google_api_key` | `AIzaSyBBv7ZTcVfrEZ-E4iu6fO4sYZZyA-vhWeM` | Firebase Android API key (client-side) |
| `google_crash_reporting_api_key` | same as above | — |
| `gcm_defaultSenderId` | `190991156195` | FCM sender |
| `project_id` | `strong-as` | Firebase project |
| `google_storage_bucket` | `strong-as.appspot.com` | Firebase Storage |

No live Stripe secret keys, no RevenueCat API keys, no OneSignal app id, no Sentry DSN were visible in the extracted material.

Google Maps Geo API_KEY meta-data is **not** declared in the manifest, so Google Maps isn't used on-device.

## 10. Boot sequence (observed)

Because `AndroidManifest.xml` declares the Application as `com.pairip.application.Application`, the Android runtime instantiates that subclass first. Its `attachBaseContext(Context)` runs:

1. **`LicenseClient.checkLicense(context)` — Pairip integrity / license gate.** If the gate refuses, `LicenseActivity` is shown and the app does not proceed.
2. `super.attachBaseContext(context)` eventually calls `MainApplication`'s own setup.
3. `MainApplication.onCreate()` calls `y.a(this)` — the lazy initializer that builds the React Host.
4. `MainActivity.onCreate(bundle)`:
   - `G().w1(new Xf.b())` — register a splash animation.
   - `com.zoontek.rnbootsplash.c.a(this, c.f46458a)` — install the bootsplash fragment with the stored splash drawable id.
   - `super.onCreate(bundle)` — React Native fabric delegate builds the UI from the `MyWorkoutApp` component inside the Hermes bundle.
   - `pg.d.h(pg.d.f65011a, this, null, 2, null)` — a helper from the dev's own `pg.d` object (invokes a module whose identity is obfuscated — most likely a Firebase / OneSignal or app-config hook).
5. Firebase, Notifee, Sentry, OneSignal, Adjust, Facebook etc. init themselves through their declared `ContentProvider`s before `MainApplication.onCreate` returns.

## 11. Architecture summary

Blast 4.12.0 is a **React Native (New Architecture: Fabric + TurboModules + Codegen + Hermes 98)** workout tracker whose native layer the developer barely touches: 7 authored classes totaling two custom ViewManagers (an interactive muscle‑map SVG renderer and a generic SVG renderer), a WebView-based Health Connect rationale screen, and standard RN host plumbing. All business logic ships as a 16 MB Hermes bundle and leans on Firebase (Auth / Analytics / Crashlytics / Messaging / Storage under project `strong-as`) as backend, RevenueCat for subscriptions (with their native paywall + customer-center activities), OneSignal + Notifee + FCM for notifications, Sentry for observability, Facebook / Google sign-in, Reanimated + Skia + Moti for motion and canvas, Vision Camera for in-app barcode scanning (ML Kit TFLite models shipped as assets), and MMKV for fast local preferences. The whole APK is wrapped in Google's **Pairip** integrity-check Application, which enforces a license / tamper gate on every cold start before the RN host ever boots.

## 12. What this report does not cover

- The **Hermes bundle itself**: strings were extracted, but the opcode stream was not disassembled (REA ships no Hermes disassembler; `hbcdump` from a matching Hermes toolchain would do it).
- **Native `.so`**: ship in the per-ABI split APK, not here. Stock Hermes, RN, Reanimated, Skia, Sentry NDK, Vision Camera, MMKV etc. native binaries are assumed unchanged.
- **Runtime behaviour**: no network capture, no device trace. Observations above are what the shipped bytes declare, not what the app actually does when it runs.
- **mapping.txt** was not supplied, so non-`com.madmustachecompany.*` identifiers come back obfuscated (one/two-letter names) from DEX.
- **Firebase Security Rules** / **backend API shapes** are server-side, not observable from the client binary.
