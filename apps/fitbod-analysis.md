# Fitbod APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + apktool 2.11.1 (static only, APK never executed).
**File:** `Fitbod.apk` (67.1 MiB) · sha256 `d552941fa8e16ec95eb3c992a03537ee08d02e10cf802abf13203a0ae40c65d5`.

**How to read this report.** Statements come from the shipped APK (manifest, DEX classes, resources, strings) unless marked:

- **[Inferred]**: deduced from names or context, not confirmed in code.
- **[Unknown]**: could not be determined from the APK.

Runtime behaviour was not observed. Keys and tokens are masked.

## 1. Identity

| Field | Value |
|---|---|
| Package | `com.fitbod.fitbod` |
| App label | **Fitbod** |
| Version name | 8.45.0-0 |
| Version code | 10,845,000 |
| min SDK / target SDK | 32 / 36 |
| JS engine | **none** — pure native Kotlin / Java |
| UI stack | **Jetpack Compose + Compose Multiplatform + legacy Fragments/XML + Data Binding** (hybrid) |
| DI | **Hilt** (Dagger) |
| Design system | **Daybreak** (internal Compose Multiplatform library, `com.fitbod.daybreak.*`) |

Unlike Hevy and Blast, which use React Native, Fitbod is a native Android app.

## 2. Signing

v2 + v3 schemes, v1 absent, v3.1 absent. Both carry the same signer:

- Subject/Issuer: `CN=Android, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
- SHA-256 fingerprint: `3c4a7bd9a693072c11a2c35acda2a03348d1da4e9e192f9ab233233ac0bf2129`
- Validity: 2019-04-12 → 2049-04-12
- RSA

This is **Google Play App Signing** (the certificate belongs to Google, not the developer). A **source stamp is present**, with the same stamp certificate as Hevy and Blast (serial `BF53FABB0B4E907F8F2A22A1B0E0D77F6DEF1060`).

## 3. Archive layout

- **4 DEX files** — `classes.dex` 9.4 MB, `classes2.dex` 10.8 MB, `classes3.dex` 11.1 MB, `classes4.dex` 132 KB (overflow). **27,872 classes, 3,245 resources.**
- **No `.so` native libraries in this APK** — native libs ship in per-ABI split APKs.
- **No React Native / no Flutter / no Hermes bundle** — confirmed: `assets/` has no `index.android.bundle`, no `flutter_assets/`, no `kernel_blob.bin`.
- **`assets/composeResources/`** — Compose Multiplatform generated resources:
  - `com.fitbod.daybreak.app.generated.resources/` — SVG drawables (`ic_attach.xml`, `ic_mic.xml`, `ic_send.xml`, `ic_thumb_down.xml`, `ic_thumb_up.xml`) and localized strings in `.cvr` files for `de`, `es`, `fr`, `pt`.
  - `com.fitbod.daybreak.generated.resources/` — the full Daybreak design system font family: **ll_akkurat** (regular / black / bold / italic / light / mono / thin, each with italic) by Lineto foundry, plus **comic_sans.ttf**.
- **`assets/com/appsflyer/internal/`** — AppsFlyer 6.18.0 internal assets (4 hashed files).
- **`assets/sentry-debug-meta.properties`**, **`assets/sentry-external-modules.txt`** — Sentry module list for symbolication.
- **`assets/PublicSuffixDatabase.list`** — OkHttp public suffix data.
- **`assets/dexopt/baseline.prof`** — ART baseline profile for faster cold-start.
- **`kotlin/` directory** — kotlin-stdlib metadata (version markers).

## 4. Permissions (50)

- **Health Connect (full suite):** READ + WRITE for `ACTIVE_CALORIES_BURNED`, `BASAL_METABOLIC_RATE`, `BODY_FAT`, `DISTANCE`, `ELEVATION_GAINED`, `EXERCISE`, `HEIGHT`, `LEAN_BODY_MASS`, `STEPS`, `TOTAL_CALORIES_BURNED`, `WEIGHT`. More complete than Hevy and far wider than Blast.
- **Bluetooth Low Energy:** `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`.
- **Location:** `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`. The app texts mention finding nearby gyms.
- **Networking:** `INTERNET`, `ACCESS_WIFI_STATE`, `ACCESS_NETWORK_STATE`.
- **Notifications / scheduling / foreground:** `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `FOREGROUND_SERVICE`, `WAKE_LOCK`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, `BROADCAST_CLOSE_SYSTEM_DIALOGS`.
- **Play / Billing / FCM:** `com.android.vending.BILLING`, `BIND_GET_INSTALL_REFERRER_SERVICE`, `com.google.android.c2dm.permission.RECEIVE`.
- **Privacy Sandbox (Android target 36):** `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_CUSTOM_AUDIENCE`, `ACCESS_ADSERVICES_TOPICS`, `AD_ID`.
- **OEM install attribution:** `com.samsung.android.mapsagent.permission.READ_APP_INFO`, `com.huawei.appmarket.service.commondata.permission.GET_COMMON_DATA`, `READ_GSERVICES`.
- **Private:** `com.fitbod.fitbod.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.

Notable absences vs. Blast: no camera, no launcher-badge manufacturer permissions.

## 5. Components (55)

| Kind | Count | Highlights |
|---|---|---|
| Activities | 16 + 1 alias | `com.fitbod.fitbod.main.MainActivity` (launcher, exported). Rest come from Iterable (`IterableInboxActivity`, `IterableInboxMessageActivity`, `IterableTrampolineActivity`), Facebook SDK, Firebase Auth (`GenericIdpActivity`, `RecaptchaActivity`), AndroidX Credentials `HiddenActivity`, Google Sign-In `SignInHubActivity`, Play Billing `ProxyBillingActivity` v1 and v2, Google API, Play Core dialog, and **`androidx.compose.ui.tooling.PreviewActivity`** (shipped — leftover from Compose preview tooling, does not run by itself). |
| Services | 17 | **`com.fitbod.fitbod.wear.MobileWearableService`** (exported) talks to the Wear OS companion app. Rest are Firebase Messaging, Firebase Sessions `SessionLifecycleService`, Iterable FCM, Google Measurement, Credential metadata, AndroidX WorkManager (job + foreground), Room invalidation **×2** (`androidx.room` and **`androidx.room3`** — both Room 2.x and Room 3.x services present), Google Datatransport, Health Connect SDK `HealthDataSdkService`. |
| Receivers | 13 | Fitbod-authored: `NotificationAlarmReceiver`, `LogSetActionReceiver` (log a set from a notification), `ChooserSelectionBroadcastReceiver`. Rest: Iterable push actions, Firebase Instance ID, Facebook token-change, AndroidX WorkManager reschedule/force-stop, Datatransport scheduler, ProfileInstaller. |
| Providers | 8 | `FileProvider` (authority `com.fitbod.fitbod.fileprovider`), `InitializationProvider` (AndroidX Startup), Firebase `FirebaseInitProvider`, **`org.jetbrains.compose.resources.AndroidContextProvider`** (Compose Multiplatform runtime provider), Facebook `FacebookInitProvider`, and **Sentry: `SentryInitProvider` + `SentryPerformanceProvider` + `SentryNdkPreloadProvider`** (all three — crash + performance + NDK). |

**0 widgets.** No camera-related components (contrast Blast).

## 6. Fitbod classes — 13,774 in `com.fitbod.*`, about 5,300 without generated code

**Total** counts every class in the package, including lambdas, inner classes and generated code. **Filtered** removes inner classes and common generated names (Hilt, Dagger factories, data binding). It is an approximation of what the team wrote.

| Package | Total | Filtered | Role |
|---|---:|---:|---|
| `com.fitbod.fitbod.data` | 1,257 | 207 | Data layer. By class name: 29 `*Repository` in `data.repositories` (66 in the whole app) and 14 `*SyncManager`, plus parsers, workers, loaders and caches. |
| `com.fitbod.fitbod.myplan` | 1,014 | 301 | "My Plan" screens. Largest groups: `main`, `focusexercises`, `injuries`, `trainingsplit`, `cardio`, `workoutsperweek`, `goal`, `stretching`, `gymswitcher`. |
| `com.fitbod.fitbod.workoutedit` | 823 | 266 | Workout editing UI. |
| `com.fitbod.fitbod.onboarding` | 575 | 205 | Account + plan onboarding. |
| `com.fitbod.fitbod.currentworkout` | 465 | 172 | Live workout session UI. |
| `com.fitbod.fitbod.db` | 382 | 163 | Main database (`AppDatabase`): 43 `*Dao` classes and 55 classes in `db.models`. |
| `com.fitbod.fitbod.exercisesets` | 372 | 135 | Set logging. |
| `com.fitbod.fitbod.nautilus` | 360 | 261 | Client for the Nautilus service (see §8), mostly data models. |
| `com.fitbod.fitbod.planworkouts` | 342 | 111 | Plan workouts. A separate `PlanWorkoutsDatabase` exists in `com.fitbod.planworkouts.db`. |
| `com.fitbod.api.mobileclient` | 337 | 160 | `BFFApi` client (Backend-for-Frontend). |
| `com.fitbod.fitbod.metros` | 237 | 127 | Metros client: strength score, benchmarks, milestones, achievements, body metrics. |
| `com.fitbod.fitbod.debug` | 233 | 80 | In-app debug menu. |
| `com.fitbod.fitbod.databinding` | 232 | 0 | Generated by Android Data Binding, so XML layouts are still in use. |
| `com.fitbod.fitbod.exercisefeedback` | 197 | 55 | Exercise feedback. |
| `com.fitbod.fitbod.customexercises` | 195 | 120 | Custom exercise CRUD. |
| `com.fitbod.fitbod.workouttab` | 186 | 44 | Main workout tab. |
| `com.fitbod.fitbod.eventqueue` | 186 | 70 | Event queue. Use for offline sync is **[Inferred]**. |
| `com.fitbod.fitbod.pastworkout` | 181 | 85 | Past workout views. |
| `com.fitbod.fitbod.gymprofile` | 174 | 60 | Gym equipment selection. |
| `com.fitbod.fitbod.optim` | 169 | 68 | Workout generation on the device — see §9. |
| `com.fitbod.fitbod.settings` | 167 | 58 | Settings. |
| `com.fitbod.fitbod.equipmentpicker` | 163 | 69 | Equipment picker. |
| `com.fitbod.fitbod.sharing` | 159 | 68 | Share a workout / referral links. |
| `com.fitbod.fitbod.bands` | 136 | 52 | Resistance band collection and combinations. |
| `com.fitbod.fitbod.postworkout` | 130 | 42 | Post-workout summary. |
| `com.fitbod.api.coach` | 117 | 55 | Coach service client. |
| `com.fitbod.fitbod.bodycomp` + `bodycompcompose` | 131 | 52 | Body composition tracker (weight, body-fat, etc.). |
| `com.fitbod.fitbod.workoutinsights` | 112 | 52 | Workout insights. |
| `com.fitbod.fitbod.log` | 108 | 41 | Workout log. |
| `com.fitbod.api.gympulse` | 102 | 45 | Gym Pulse client: gyms, memberships, squads and activity feed. |
| `com.fitbod.fitbod.login` | 95 | 30 | Login flow. |
| `com.fitbod.fitbod.exercisehistory` | 91 | 39 | Exercise history views. |
| `com.fitbod.daybreak.app` | 84 | 51 | Daybreak app-specific components. |
| `com.fitbod.fitbod.clubs` | 82 | 22 | Clubs tab: choose your gym and find nearby gyms. |
| `com.fitbod.fitbod.mobileclient` | 81 | 31 | Mobile client support code. |
| `com.fitbod.fitbod.healthconnect` | 80 | 15 | Health Connect bridge (see §8). |
| `com.fitbod.fitbod.savedworkouts` | 79 | 21 | Saved workouts. |
| `com.fitbod.fitbod.calibration` | 79 | 28 | Short strength assessment (push-ups, squats, core; about 5 minutes) used to adjust weight recommendations. |

(Smaller packages omitted, such as `heartrate`, `blimp`, `coach`, `coachmarks`, `prism`, `gatekeeper`, `linkvault`, `wear`, `autoimportworkout` and `benchmarks`.)

### Daybreak design system

`com.fitbod.daybreak.*` — **157 classes** split roughly:

- `daybreak.app` (84), `daybreak.text` (19), `daybreak.theme` (15), `daybreak.viewcompat` (7), `daybreak.graphics` (4), `daybreak.generated` (5).
- Top-level components: `DaybreakButton*` (CompoundButton with `DaybreakButtonScope`, `DaybreakButtonState`, `DaybreakButtonType`, `DaybreakButtonAnimation`, `DaybreakButtonColorOverrides`), `DaybreakCheckboxKt`, `GlassIconButtonKt`, `HorizontalPagerIndicatorKt`, `AnimatedCounterKt` (with `Digit`), `OutlinedTextFieldKt`, `ShimmerKt`, `SurfaceBoxKt`, `CloseButtonKt`.
- Previews are included (`com.fitbod.daybreak.preview`).

This is Fitbod's internal design system, built with Compose Multiplatform and shipped with its own fonts (Akkurat, plus Comic Sans, whose purpose is **[Unknown]**).

## 7. Boot sequence (observed)

The manifest declares `com.fitbod.fitbod.main.MainApplication`. It extends `BaseApplication`, which extends the Hilt-generated `Hilt_BaseApplication`. `MainApplication.onCreate()` calls `super.onCreate()`, then starts Branch and AppsFlyer. `BaseApplication.onCreate()`, abridged with comments added by this report:

```java
public void onCreate() {
    h.d(this);                                  // obfuscated
    instance = this;
    super.onCreate();                           // Hilt_BaseApplication.onCreate
    AnalyticsLogger.mAnalyticsLogger.h(
        this.mAppScope,                         // Hilt-injected app-wide CoroutineScope
        this.mIoDispatcher);                    // IO dispatcher
    registerActivityLifecycleCallbacks(this.mActivityLifecycleCallbacks);
    registerActivityLifecycleCallbacks(this.mPlanWorkoutsForegroundObserver);
    if (this.mKeyValueRepository.b(false)) {    // condition obfuscated
        this.mPlanLayerEnrollmentAccessor.d();
    }
    this.mPlanWorkoutsStartup.b();              // kick plan-worker startup
    this.mWorkoutPreviewScheduler.k();          // schedule workout preview builds
    NautilusDailyWorker.INSTANCE…               // daily worker; its task was not traced
    …
}
```

Many AndroidX Startup initializers also run before `onCreate` returns (declared as `<meta-data>` under `InitializationProvider`):

- `androidx.emoji2.text.EmojiCompatInitializer`
- `androidx.lifecycle.ProcessLifecycleInitializer`
- **`com.juul.kable.KableInitializer`** — [Juul Labs Kable](https://github.com/JuulLabs/kable), the Kotlin Multiplatform BLE library — initialised at launch.
- `com.juul.tuulbox.coroutines.TuulboxCoroutinesInitializer`
- `androidx.profileinstaller.ProfileInstallerInitializer`
- `okhttp3.internal.platform.PlatformInitializer`

`MainActivity.onCreate` (abridged): injects fonts via a `FontInjector`, chooses a status-bar insets controller by API level, picks a Compose `Theme` variant, wires edge-to-edge insets on the window, calls `setContentView(R.layout.activity_main)` (so an **XML layout is still the root** — Compose is embedded inside Fragments and nested `ComposeView`s), installs back-dispatcher and `FragmentManager$FragmentLifecycleCallbacks`, then kicks `DeepLinkViewModel`, `SharingDialogManager`, and an `EventObserver` for app-wide events.

## 8. Backend services on `fitbod.me`

Hosts come from the DEX strings; roles come from client classes and method signatures. Most services also have a `*.staging.fitbod.me` host.

| Host | What it is |
|---|---|
| **`nautilus.fitbod.me`** | Main data API: exercise search, workout config, workouts, user profile, injuries, saved workouts (`searchExercises`, `putWholeWorkout`, `putUserInjury`…). |
| `mobile-api.fitbod.me` | `BFFApi` (Backend-for-Frontend). Link between this host and that client is **[Inferred]**. |
| `coach.fitbod.me` | `CoachApi`. Whether it uses AI is **[Unknown]**. |
| `pyserve.fitbod.me` | Generates **new workouts** (`APINewWorkoutRequest/Response`) and **workout insights**, with feedback. Python and machine learning behind it are **[Inferred]** from the name. |
| `gympulse.fitbod.me` | Social features by gym: memberships, squads, activity feed, gym statistics. Nothing found supports the earlier claim that it shows how busy a gym is. |
| `billing.fitbod.me` | Billing **[Inferred]** from the name. |
| `blimp.fitbod.me` | Banners in the app (`BlimpRepository`). |
| `gate-keeper.fitbod.me` | Login and sign-up: email, token and login code. |
| `liftsnap.fitbod.me` | Imports workouts from an image. The app text says "handwritten plans, screenshots, and more". |
| `linkvault.fitbod.me` | Returns an `APIKeysResponse`, so it appears to deliver keys to the app **[Inferred]**. It is not a share-link service. |
| `metros.fitbod.me` | Strength score, benchmarks, milestones, achievements, exercise history, body and population metrics. |
| `moe.fitbod.me` | **[Unknown]**. |
| `partnerio.fitbod.me` | Strava connection. |
| `prism.fitbod.me` | Chat: requests, answers, clarification questions and adjustments. |
| `app.fitbod.me`, `app-media.fitbod.me`, `static.fitbod.me` | App and media files **[Inferred]** from the names. |
| `shop.fitbod.me` | Shop **[Inferred]** from the name. |

### Health Connect bridge

`com.fitbod.fitbod.healthconnect.*` (80 classes): `FitbodToHCMapper` maps Fitbod's own exercise sessions into Health Connect's `ExerciseSessionRecord`; `HCBodyCompImporterRepository` pulls body-composition metrics *in* from Health Connect and turns them into `APIUserMetricRequest`s. Uses `HCEnabledHelper` as a feature-flag wrapper.

### Heart rate over Bluetooth

`com.fitbod.heartrate.*` (78 classes, 39 filtered) has `BluetoothManager`, `HeartRateGatt`, `ScannedDevice` and device screens for Bluetooth monitors and Wear OS. This is the Bluetooth use found in the app, and the likely reason for the Kable library **[Inferred]**. Resistance bands are only an equipment list.

### Wear OS companion

`com.fitbod.fitbod.wear.*`: `MobileWearableService` (exported, so the watch app can connect), `MobileEventsSender`, `WearDataSender` ("ensureDataInitialized" at first connect).

## 9. Workout generation on the device (`com.fitbod.fitbod.optim`)

The app has its own workout generator (`Optim`), not only calculations:

- `OptimExercisesCalculator`, `OptimExercisesRanker`, `OptimExerciseRankingCalculator`, `OptimExerciseDeterminer` — choose and rank exercises.
- `OptimSetGroupGenerator`, `CircuitGenerator`, `CardioSetGroupGenerator` — build sets, circuits and cardio.
- `HistoricalMaxCalculator`, `OneRepMaxCapabilityAdjustmentCalculator` — use past maximums.

- `WorkoutMuscleGroupsDeterminer` — figures out which muscles a workout actually targets.
- `WorkoutDetailsDeterminer` — derives workout details.
- `WorkoutCaloriesCalculator` (+ `_Factory`) — calorie estimation.
- `WeightRounder` — rounds target weights to plate increments / band combos.
- `WarmUpSetsGenerator` + `WarmUpCoolDownRoutineGenerator` — on-device warmup/cooldown generation.
- `optim.exerciseschemes` — set and rep schemes.

The server can also generate workouts, through `pyserve`. When the app uses each one is **[Unknown]**. The roles above come from class names and signatures; the algorithms were not read.

## 10. Third-party SDKs

From manifest meta-data, Startup initializers, and DEX class inventory:

- **Hilt** (Dagger) — DI. Virtually every ViewModel is `*ViewModelFactory` / `*ViewModelAssistedFactory_Impl`, Hilt-generated.
- **Jetpack Compose + Compose Multiplatform** — UI. `androidx.compose.ui.tooling.PreviewActivity` present.
- **Android Data Binding** — `com.fitbod.fitbod.databinding` has 232 generated classes.
- **Room** — both `androidx.room` and `androidx.room3` are present. There are two databases, `AppDatabase` and `PlanWorkoutsDatabase`; which uses which version is **[Unknown]**.
- **OkHttp** — HTTP client (plus `PublicSuffixDatabase.list` asset and `PlatformInitializer`).
- **kotlinx.coroutines** — primary async model.
- **Glide** (image loading) with OkHttp integration.
- **Juul Kable** + **Tuulbox Coroutines** — Bluetooth (see §8, heart rate).
- **Firebase** — Auth, Analytics, Messaging, Storage, Crashlytics, Sessions, Installations and Datatransport. The **AppCheck** library is included, but no Play Integrity provider was found, so whether it is active is **[Unknown]**.
- **Google Sign-In** + **androidx.credentials** (play-services credentials provider).
- **Google Play Billing v9.0.0** (declared in meta-data `com.google.android.play.billingclient.version`).
- **Facebook SDK** (login) — app id and client token from resources.
- **Branch.io** (deep linking) — live key present (masked), TestMode=false.
- **Iterable** (marketing and push) — API key present (masked). Includes inbox screens.
- **AppsFlyer 6.18.0** (install attribution) — database `afpurchases.db`.
- **Sentry (Android + NDK)** — DSN in the manifest (masked), auto-init off, trace sample rate **1.0**, `attach-screenshot=true`, `attach-view-hierarchy=true`.
- **Health Connect SDK** (androidx.health.platform).
- **AndroidX WorkManager**.
- **androidx.profileinstaller** + baseline profile.

## 11. Keys and secrets embedded

Values that work as keys are masked. Keys of these types are commonly shipped in apps, but what these ones allow was not tested, and the Iterable key in particular deserves a check by its owner.

| Resource | Value |
|---|---|
| `app_name` | `Fitbod` |
| `project_id` | `fitbod-f9767` |
| `google_app_id` | `1:215898486322:android:cc164b4fb47f3494216e2b` |
| `google_api_key` | `AIza…` (masked) |
| `google_storage_bucket` | `fitbod-f9767.appspot.com` |
| `gcm_defaultSenderId` | `215898486322` |
| `default_web_client_id` | `215898486322-…` (masked) |
| `branch_app_id` | `key_live_…` (masked) |
| `iterable_api_key` | `6207…` (masked) |
| Sentry DSN | `https://…@o380760.ingest.us.sentry.io/…` (masked) |

The Facebook app id and client token are also in `strings.xml`. No RevenueCat or OneSignal classes were found: the app includes **Play Billing** for subscriptions and **Iterable + Firebase Messaging** for push.

## 12. Architecture summary

Fitbod 8.45.0-0 is a large native Android app with about 5,300 classes after removing generated code. It uses Hilt, Room and OkHttp, and mixes Jetpack Compose with Fragments, XML and Data Binding. Its design system, Daybreak, is a separate Compose Multiplatform library.

Main features found: personal plan, workout logging, workout generation on the device and on the server, strength assessment, image import, chat, gym squads and feed, Strava, resistance bands, body composition, insights, heart rate over Bluetooth, Health Connect in both directions and a Wear OS companion. There are no home-screen widgets.

The backend is split into many `fitbod.me` services, with Firebase used for login, analytics, push, files and crash reports.

## 13. Three-app comparison

| | **Hevy 3.6.2** | **Blast 4.12.0** | **Fitbod 8.45.0-0** |
|---|---|---|---|
| Package | `com.hevy` | `com.madmustachecompany.workoutapp` | `com.fitbod.fitbod` |
| Framework | **React Native (Expo SDK 58) + Hermes 99** | **React Native (bare, New Architecture) + Hermes 98** | **Native Kotlin + Jetpack Compose + CMP** |
| Classes (total / own) | 17,333 / **131** | 20,895 / **7** | 27,872 / **about 5,300** (13,774 with generated code) |
| DI | — | — | **Hilt** |
| Local data | SQLite (`WorkoutStorage`) + JSON files (`BigStorage`) | **WatermelonDB** + MMKV | **Room**, two databases, 43 DAOs in the main one |
| Backend | `api.hevyapp.com` | **[Unknown]**; Firebase project `strong-as` for Auth and Storage | Many `*.fitbod.me` services + Firebase Auth |
| Push | FCM | FCM + OneSignal + Notifee | FCM + Iterable |
| Error tracking | Sentry + NDK | Sentry + NDK | Sentry + NDK + screenshots + view hierarchy |
| Subscriptions | RevenueCat | RevenueCat | Play Billing |
| Analytics | Amplitude, Adjust | Firebase Analytics, TikTok Business | Firebase Analytics, AppsFlyer, Branch |
| Integrity | Not examined | **Pairip** license check | AppCheck library present; use **[Unknown]** |
| Health and devices | Wear OS + Health Connect | Health Connect | Wear OS + Health Connect + Bluetooth heart rate |
| Widgets | **10 Jetpack Glance widgets** | 0 | 0 |
| Image/photo editing | img.ly PESDK/VESDK | — | — |
| Barcode library | ML Kit component present | ML Kit, with models in the APK | — |

Hevy and Blast keep most of their logic in JavaScript; Hevy adds 22 native modules of its own and Blast almost none. Fitbod is written natively and has far more native code of its own.

## 14. What this report does not cover

- **No runtime capture**, no network trace, no device run. Observations are of the shipped bytes only.
- **No mapping.txt / deobfuscation key** — non-`com.fitbod.*` identifiers come back obfuscated (single-letter method names in some generated classes).
- **`*.so` native libraries ship in per-ABI split APKs**, not in this base. Stock Sentry NDK, Kable BLE, SQLite, and Firebase native binaries are assumed unchanged.
- **Server-side logic**, including how `pyserve` generates workouts, is not visible in the APK.
- **Firebase Security Rules / AppCheck policies / backend auth** are server-side and not observable.
