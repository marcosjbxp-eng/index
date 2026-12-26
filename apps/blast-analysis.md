# Blast APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + apktool 2.11.1 (static only, APK never executed).
**File:** `Blast.apk` (46.7 MiB) · sha256 `995446e678d44f36d9492956c34ac4cda938e593aba56595b2bddf861b030d03`.

**How to read this report.** Statements come from the shipped APK (manifest, DEX classes, resources, strings) unless marked:

- **[Inferred]**: deduced from names or context, not confirmed in code.
- **[Unknown]**: could not be determined from the APK.

Runtime behaviour was not observed. Keys and tokens are masked.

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
| Developer | Mad Mustache Company **[Inferred]** (from the package name) |

### Firebase project name
The Firebase project is named `strong-as`, not "blast". The reason is **[Unknown]**. An earlier version of this report claimed that Blast is a rebrand of the Strong app; the APK does not support that. The mentions of "Strong" and `getstrong.fit` in the bundle are source notes in the exercise texts, next to similar notes for bodybuilding.com, fitnessvolt.com and others.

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

`com.pairip.*` is the license and integrity protection that Google Play adds to an app **[Inferred]** (from the package and known use). In this APK it:

- Calls the license check each time the app process starts.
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
- **Camera:** `CAMERA`. The bundle has `scanWorkout` texts and the APK ships ML Kit barcode models; which feature uses which is **[Unknown]**.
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

Blast has **no JS→native bridge modules** of its own beyond the two view managers. Most app logic is therefore in the Hermes bundle, on top of third-party modules.

## 8. Third-party React Native modules present

From the DEX class inventory and bundle strings. Codegen specs such as `NativeAsyncStorageModuleSpec` and `NativeSafeAreaContextSpec` show that New Architecture modules are shipped; not every module was checked.

- **@react-native-async-storage/async-storage** (`com.reactnativecommunity.asyncstorage.AsyncStorageModule`).
- **@react-native-clipboard/clipboard** (`ClipboardModule`).
- **WatermelonDB** (`com.nozbe.watermelondb.*`: `WMDatabase`, `WMDatabaseBridge`, `WMDatabaseDriver`) — local SQLite database. The tables and what they hold were not extracted.
- **react-native-mmkv** (`com.mrousavy.mmkv.*`; `createMMKV` in the bundle) — key-value store.
- **react-native-svg** (`com.horcrux.svg.*`).
- **react-native-gesture-handler** (`com.swmansion.gesturehandler.*`).
- **react-native-reanimated** (`com.swmansion.reanimated.*`).
- **react-native-safe-area-context** (`com.th3rdwave.safeareacontext.*`).
- **react-native-vision-camera** (`com.mrousavy.camera.*`). Use for barcode scanning is **[Inferred]**.
- **Notifee** (`app.notifee.core.*`) — local notifications + foreground service + alarms.
- **react-native-onesignal** (`com.onesignal.*`) — push (coexists with FCM/RN-Firebase).
- **@react-native-firebase**: Analytics, App, Auth, Crashlytics, Messaging, **Remote Config** and **Storage**. The native Firestore and Functions modules are not present.
- **react-native-purchases** (RevenueCat — `com.revenuecat.purchases.*` + native Paywall Activity + CustomerCenter Activity + Amazon adapter).
- **@sentry/react-native** (`io.sentry.*` + NDK provider).
- **react-native-fbsdk-next** (Facebook SDK; `FacebookContentProvider873850573275882`).
- **react-native-tiktok-business** (`com.tiktok.TikTokBusinessSdk`) — TikTok event tracking.
- **react-native-bootsplash** (`com.zoontek.rnbootsplash.*`).
- **react-native-localize** (`com.zoontek.rnlocalize.*`).
- **react-native-permissions** (`com.zoontek.rnpermissions.*`).
- **react-native-performance** (`com.oblador.performance.StartTimeProvider`).
- **react-native-skia** (Shopify's — present in Hermes bundle string list).
- **Moti** (animation lib on top of Reanimated — `moti_useMotifyJs9` symbol in bundle).

## 9. Backend and secrets

### Backends found in the Hermes bundle

- `https://blastworkout.app` — main website. Paths seen: `/applink/?workout=<id>`, `/{en\|fr}/privacy-policy`, `/en/shared/workouts/…`.
- `https://link.blastworkout.app` — short-link / deep-link host.
- `https://api.revenuecat.com` — RevenueCat API.
- `https://o1007683.ingest.us.sentry.io` — Sentry (the DSN is in the bundle). A second Sentry host, `o447951.ingest.sentry.io`, appears with the same key in Hevy, so it probably belongs to a shared library **[Inferred]**.
- `https://rnfirebase.io`, `https://sentry.io` / `docs.sentry.io`, `https://www.revenuecat.com` — docs / SDK references.

No `api.blastworkout.app` host was found. Which server receives workout data is **[Unknown]**: Firebase Auth and Storage are present, but the native Firestore and Functions modules are not, and the bundle code was not decompiled.

### Keys embedded in resources

From the decoded `res/values/strings.xml`. Values that work as keys are masked. Keys of these types are commonly shipped in apps, but what these ones allow was not tested.

| Resource | Value | Nature |
|---|---|---|
| `app_name` | `Blast` | display |
| `facebook_app_id` | `873850573275882` | public id |
| `facebook_client_token` | `c741…` (masked) | Facebook client token |
| `default_web_client_id` | `190991156195-…` (masked) | OAuth client id |
| `google_app_id` | `1:190991156195:android:2ba1ef18190cd5d56c16d6` | Firebase Android App ID |
| `google_api_key` | `AIza…` (masked) | Firebase Android API key |
| `google_crash_reporting_api_key` | same as above | — |
| `gcm_defaultSenderId` | `190991156195` | FCM sender |
| `project_id` | `strong-as` | Firebase project |
| `google_storage_bucket` | `strong-as.appspot.com` | Firebase Storage |

The string scan did not find Stripe secret keys, RevenueCat API keys or a OneSignal app id. That does not prove they are absent.

The manifest does not declare a Google Maps API key.

## 10. Boot sequence (observed)

Because `AndroidManifest.xml` declares the Application as `com.pairip.application.Application`, the Android runtime instantiates that subclass first. Its `attachBaseContext(Context)` runs:

1. **`LicenseClient.checkLicense(context)` — Pairip license check.** What happens when it fails was not traced; `LicenseActivity` probably blocks the app **[Inferred]**.
2. `super.attachBaseContext(context)` eventually calls `MainApplication`'s own setup.
3. `MainApplication.onCreate()` calls `y.a(this)` — the lazy initializer that builds the React Host.
4. `MainActivity.onCreate(bundle)`:
   - `G().w1(new Xf.b())` — register a splash animation.
   - `com.zoontek.rnbootsplash.c.a(this, c.f46458a)` — install the bootsplash fragment with the stored splash drawable id.
   - `super.onCreate(bundle)` — React Native fabric delegate builds the UI from the `MyWorkoutApp` component inside the Hermes bundle.
   - `pg.d.h(pg.d.f65011a, this, null, 2, null)` — obfuscated helper; purpose **[Unknown]**.
5. SDKs that declare a `ContentProvider` (Firebase, Notifee, Sentry, Facebook, ML Kit) are initialised by Android before `Application.onCreate`.

## 11. Architecture summary

Blast 4.12.0 is a **React Native app (New Architecture, Hermes 98)** with a very small native layer of its own: 7 classes, including two view managers (muscle map and generic SVG), a Health Connect rationale screen and the React Native host. Most logic is in the 16 MB Hermes bundle. It stores data locally with **WatermelonDB** and MMKV, and uses Firebase (Auth, Analytics, Crashlytics, Messaging, Remote Config, Storage), RevenueCat for subscriptions, OneSignal, Notifee and FCM for notifications, and Sentry for errors. A **Pairip** license check runs before the React Native host starts. The server that syncs workouts is **[Unknown]**.

## 12. What this report does not cover

- The **Hermes bundle itself**: strings were extracted, but the opcode stream was not disassembled (REA ships no Hermes disassembler; `hbcdump` from a matching Hermes toolchain would do it).
- **Native `.so`**: ship in the per-ABI split APK, not here. Stock Hermes, RN, Reanimated, Skia, Sentry NDK, Vision Camera, MMKV etc. native binaries are assumed unchanged.
- **Runtime behaviour**: no network capture, no device trace. Observations above are what the shipped bytes declare, not what the app actually does when it runs.
- **mapping.txt** was not supplied, so non-`com.madmustachecompany.*` identifiers come back obfuscated (one/two-letter names) from DEX.
- **Firebase Security Rules** / **backend API shapes** are server-side, not observable from the client binary.
