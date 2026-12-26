# Blast APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + apktool 2.11.1 + hermes-dec 0.1.8 (static only, APK never executed).
**File:** `Blast.apk` (46.7 MiB) · sha256 `995446e678d44f36d9492956c34ac4cda938e593aba56595b2bddf861b030d03`.

**How to read this report.** Statements come from the shipped APK (manifest, DEX classes, resources, strings) unless marked:

- **[Inferred]**: deduced from names or context, not confirmed in code.
- **[Unknown]**: could not be determined from the APK.

Runtime behaviour was not observed. Keys and tokens are masked. "Module N" is the Metro module number in the decompiled JavaScript bundle, so a claim can be checked again.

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
- **Camera:** `CAMERA`. The bundle has `scanWorkout` texts and the APK ships ML Kit barcode models; the decompiled code uses the camera only to read QR codes of shared workouts (section 9).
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
- **WatermelonDB** (`com.nozbe.watermelondb.*`: `WMDatabase`, `WMDatabaseBridge`, `WMDatabaseDriver`) — local SQLite database and the main store of the app (schema in section 9).
- **react-native-mmkv** (`com.mrousavy.mmkv.*`; `createMMKV` in the bundle) — key-value store.
- **react-native-svg** (`com.horcrux.svg.*`).
- **react-native-gesture-handler** (`com.swmansion.gesturehandler.*`).
- **react-native-reanimated** (`com.swmansion.reanimated.*`).
- **react-native-safe-area-context** (`com.th3rdwave.safeareacontext.*`).
- **react-native-vision-camera** (`com.mrousavy.camera.*`). The scan screen (module 5288) asks for the `qr` code type only.
- **Notifee** (`app.notifee.core.*`) — local notifications + foreground service + alarms.
- **react-native-onesignal** (`com.onesignal.*`) — push (coexists with FCM/RN-Firebase).
- **@react-native-firebase**: Analytics, App, Auth, Crashlytics, Messaging, **Remote Config** and **Storage**. The native Firestore and Functions modules are not present. The bundle does not contain the JavaScript side of Messaging, only the native part is shipped.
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

## 9. How the app works (decompiled JavaScript)

The Hermes bundle was decompiled in full: 6,043 modules and 49,846 functions. Variable names are lost, but function names, object keys and texts are readable. hermes-dec marks bytecode 98 as not formally supported and warned about closure registers it could not resolve, so the main claims below were read in context, not taken from strings alone.

### Where the workouts go
**No server of Blast's own that receives the workout history was found.** The history lives in SQLite on the phone. WatermelonDB's `synchronize` is never set up (`pullChanges` and `pushChanges` do not occur), and there is no API base URL. Workout data leaves the phone in these ways:

| Path | When | What | Where |
|---|---|---|---|
| Google Drive backup (modules 4584, 4585, 4598) | By hand, or automatically (see below) | Exercises, workouts, workout exercises, notes, sets, measurements | The user's own Drive, hidden `appDataFolder`, file `backup-v2.json` (older: `backup.json`) |
| JSON backup (module 5235) | By hand | Same data | `blast_backup_<date>.zip`, sent to the Android share sheet |
| CSV export (module 3990) | By hand | Workouts or body measurements | Share sheet |
| Shared workout (module 4834) | When the share sheet of a workout opens | That one workout | Firebase Storage of the developer |
| Analytics (modules 3240, 3241) | During use | Events, some with training and body data (see below) | Firebase Analytics |
| Health Connect | After the user connects it | Exercise session, active calories, weight | Health Connect on the phone |

**Automatic Drive backup** runs at most once per calendar day. It needs all of: Premium, Google sign-in, the option turned on, a first backup already made, and internet.

The backup is plain JSON; no encryption was found in the backup code. It carries an MD5 checksum made with a fixed text in the app, which detects damage but does not protect the content. The settings (`info`), `programs` and `widgets` tables are **not** in the backup.

### Sharing a workout
1. The workout becomes JSON, without custom exercises, then UTF-8 and Base64.
2. The SHA-256 of that text becomes the file name: `/shared/workouts/<hash>.blast` in Firebase Storage.
3. The link is `https://blastworkout.app/applink/?workout=<hash>`, also shown as a QR code.
4. Whoever opens the link or scans the code downloads the file and imports the workout.

The upload happens when the share sheet opens, before the user picks an app to share with. Anyone with the link can probably read the file **[Inferred]**; the Storage rules are on the server. No code that deletes a shared file was found.

### Data sent to Firebase Analytics
Every event carries the installation's `identifier`. Some events carry more:

- `measurement`: the measurement type, the date and **the value** (for example weight or waist).
- `ExerciseUsed`: the exercise, equipment and repetitions of each set.
- `FinishWorkout`: workout id and name.
- `onboarding_user_sex`: the chosen answer.

TikTok receives finished workouts, completed purchases (`SUBSCRIBE`) and the end of the onboarding as events. OneSignal receives a `user_type = premium` tag, and Sentry the RevenueCat user id. Whether the user is asked for consent first was not checked.

### Account
There is no Blast account. The app signs in to Firebase **anonymously** at start (module 6013). Google sign-in is used for the Drive backup.

### Local database (WatermelonDB, schema version 50, module 1528)

| Table | Holds |
|---|---|
| `exercises`, `muscles`, `exercise_primary_muscles`, `exercise_secondary_muscles` | Exercise catalogue, including custom ones |
| `workouts` | Finished workouts, pending ones and routines (`is_template`), with calories and times |
| `workout_exercises`, `workout_exercise_notes`, `sets` | Exercises of a workout; reps, weight, duration, distance, steps, RPE |
| `programs` | Progress in a program (`slug`, `current_index`) |
| `measurements` | Weight and 15 body measurements |
| `info` | Settings, units, sex, birth date, height, goals, rest timers |
| `widgets`, `data_migrations` | Home cards and internal migrations |

### Workout generator
The events are called `generate_workout_ai`, but the generator (modules 5533, 5732) is **code with rules and random choice**, running on the phone. No AI service or model was found. It takes a "recipe" of muscle groups, filters exercises by level and by push/pull, picks among them with the `Chance` library, then adds sets and, if chosen, supersets, warm-up, abs and cardio.

### Formulas
- **1RM:** `weight × (1 + reps / 30)` (Epley). The reverse gives the weight for a number of reps.
- **Duration of a generated workout:** based on sets, reps and exercises, plus 10%.
- **Calories of a generated workout:** 6.125 per minute, the same for everyone.

### Free plan limits
Built-in values; Remote Config can change the routine cutoff date.

| Limit | Free |
|---|---|
| Routines | 2, or 3 for users first seen before the cutoff date (2026-07-20) |
| Workouts per week | 2 |
| Pending workouts | 2 (the check exists, but no screen that uses it was found) |
| Generated workouts per week | 3 |
| Programs | First week only |

The app's own texts also list these as Premium only: backup and restore, CSV export, RPE, special sets, adding several sets at once, restarting a workout, automatic weights, and advanced statistics. Premium comes from the RevenueCat entitlement, plus a small device list written in the code.

### Remote Config
It controls the paywall at start and after onboarding, sale days, introductory offers, review requests, the yearly review button and the list of developer user ids.

## 10. Hosts and secrets

### Hosts found in the Hermes bundle

- `https://blastworkout.app` — main website. Paths seen: `/applink/?workout=<id>`, `/{en\|fr}/privacy-policy`, `/en/shared/workouts/…`.
- `https://link.blastworkout.app` — also accepted as a share link host.
- `https://www.googleapis.com` — Google Drive API, for the backup.
- `https://api.revenuecat.com` — RevenueCat API.
- `https://o1007683.ingest.us.sentry.io` — Sentry (the DSN is in the bundle). A second Sentry host, `o447951.ingest.sentry.io`, appears with the same key in Hevy, so it probably belongs to a shared library **[Inferred]**.
- `https://rnfirebase.io`, `https://sentry.io` / `docs.sentry.io`, `https://www.revenuecat.com` — docs / SDK references.

No `api.blastworkout.app` host was found, which fits section 9: the app does not sync workouts with a server of its own.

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

The bundle also has a RevenueCat public key (`goog_…`, masked) and a OneSignal app id (masked). An earlier version of this report said they were not found. No Stripe secret key was found.

The manifest does not declare a Google Maps API key.

## 11. Boot sequence (from the code)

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

## 12. Architecture summary

Blast 4.12.0 is a **React Native app (New Architecture, Hermes 98)** with a very small native layer of its own: 7 classes, including two view managers (muscle map and generic SVG), a Health Connect rationale screen and the React Native host. Most logic is in the 16 MB Hermes bundle. It is **local-first**: workouts stay in **WatermelonDB** on the phone, with an optional backup in the user's Google Drive. MMKV holds small values. It uses Firebase (Auth, Analytics, Crashlytics, Messaging, Remote Config, Storage), RevenueCat for subscriptions, OneSignal, Notifee and FCM for notifications, and Sentry for errors. A **Pairip** license check runs before the React Native host starts. No server of its own that syncs workouts was found; only shared workouts go to the developer's Firebase Storage, and usage events to Firebase Analytics.

## 13. What this report does not cover

- **Parts of the bundle**: all of it was decompiled, but only the modules cited in section 9 were read. The decompiled code is not in this repository, because it is the developer's code.
- **Native `.so`**: ship in the per-ABI split APK, not here. Stock Hermes, RN, Reanimated, Skia, Sentry NDK, Vision Camera, MMKV etc. native binaries are assumed unchanged.
- **Runtime behaviour**: no network capture, no device trace. Observations above are what the shipped bytes declare, not what the app actually does when it runs.
- **mapping.txt** was not supplied, so non-`com.madmustachecompany.*` identifiers come back obfuscated (one/two-letter names) from DEX.
- **Firebase Storage rules** and Remote Config values set on the server are not visible in the APK.
