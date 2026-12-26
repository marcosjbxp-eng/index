# Fitbod APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + apktool 2.11.1 (static only, APK never executed).
**File:** `Fitbod.apk` (67.1 MiB) · sha256 `d552941fa8e16ec95eb3c992a03537ee08d02e10cf802abf13203a0ae40c65d5`.

All facts below are static observations of the shipped APK's manifest, DEX classes, decoded resources, and raw DEX string table. Runtime behaviour was not observed.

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
| Developer | Fitness AI, Inc. (Fitbod) |

Unlike Hevy (RN + Expo) and Blast (RN + Pairip), Fitbod is a **traditional modern native Android app** at a very mature scale.

## 2. Signing

v2 + v3 schemes, v1 absent, v3.1 absent. Both carry the same signer:

- Subject/Issuer: `CN=Android, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
- SHA-256 fingerprint: `3c4a7bd9a693072c11a2c35acda2a03348d1da4e9e192f9ab233233ac0bf2129`
- Validity: 2019-04-12 → 2049-04-12
- RSA

This is **Google Play App Signing** (the signing cert belongs to Google Play, not the developer). No source stamp was attached — different from Hevy's and Blast's.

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
- **Location:** `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (BLE scanning on older Android + "find a gym").
- **Networking:** `INTERNET`, `ACCESS_WIFI_STATE`, `ACCESS_NETWORK_STATE`.
- **Notifications / scheduling / foreground:** `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `FOREGROUND_SERVICE`, `WAKE_LOCK`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, `BROADCAST_CLOSE_SYSTEM_DIALOGS`.
- **Play / Billing / FCM:** `com.android.vending.BILLING`, `BIND_GET_INSTALL_REFERRER_SERVICE`, `com.google.android.c2dm.permission.RECEIVE`.
- **Privacy Sandbox (Android target 36):** `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_CUSTOM_AUDIENCE`, `ACCESS_ADSERVICES_TOPICS`, `AD_ID`.
- **OEM install attribution:** `com.samsung.android.mapsagent.permission.READ_APP_INFO`, `com.huawei.appmarket.service.commondata.permission.GET_COMMON_DATA`, `READ_GSERVICES`.
- **Private:** `com.fitbod.fitbod.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.

Notable absences vs. Blast: no camera, no launcher-badge manufacturer permissions.

## 5. Components (56)

| Kind | Count | Highlights |
|---|---|---|
| Activities | 16 + 1 alias | `com.fitbod.fitbod.main.MainActivity` (launcher, exported). Rest come from Iterable (`IterableInboxActivity`, `IterableInboxMessageActivity`, `IterableTrampolineActivity`), Facebook SDK, Firebase Auth (`GenericIdpActivity`, `RecaptchaActivity`), AndroidX Credentials `HiddenActivity`, Google Sign-In `SignInHubActivity`, Play Billing `ProxyBillingActivity` v1 and v2, Google API, Play Core dialog, and **`androidx.compose.ui.tooling.PreviewActivity`** (shipped — leftover from Compose preview tooling, does not run by itself). |
| Services | 17 | **`com.fitbod.fitbod.wear.MobileWearableService`** (exported) talks to the Wear OS companion app. Rest are Firebase Messaging, Firebase Sessions `SessionLifecycleService`, Iterable FCM, Google Measurement, Credential metadata, AndroidX WorkManager (job + foreground), Room invalidation **×2** (`androidx.room` and **`androidx.room3`** — both Room 2.x and Room 3.x services present), Google Datatransport, Health Connect SDK `HealthDataSdkService`. |
| Receivers | 13 | Fitbod-authored: `NotificationAlarmReceiver`, `LogSetActionReceiver` (log a set from a notification), `ChooserSelectionBroadcastReceiver`. Rest: Iterable push actions, Firebase Instance ID, Facebook token-change, AndroidX WorkManager reschedule/force-stop, Datatransport scheduler, ProfileInstaller. |
| Providers | 8 | `FileProvider` (authority `com.fitbod.fitbod.fileprovider`), `InitializationProvider` (AndroidX Startup), Firebase `FirebaseInitProvider`, **`org.jetbrains.compose.resources.AndroidContextProvider`** (Compose Multiplatform runtime provider), Facebook `FacebookInitProvider`, and **Sentry: `SentryInitProvider` + `SentryPerformanceProvider` + `SentryNdkPreloadProvider`** (all three — crash + performance + NDK). |

**0 widgets.** No camera-related components (contrast Blast).

## 6. App-authored classes — ~13,774 in `com.fitbod.*`

By package group, strictly counted from the DEX class table:

| Package | Classes | Role |
|---|---:|---|
| `com.fitbod.fitbod.data` | **1,257** | Repositories (669), **sync managers (344)**, parsers (98), **workers (80)**, loaders (26), caches (14), use cases (11), datasources (8), mappers (6) — the classic data layer. |
| `com.fitbod.fitbod.myplan` | **1,014** | "My Plan" — the AI-personalised plan builder UI. Sub-features: `main` (274), `focusexercises` (181), `injuries` (112), `trainingsplit` (64), `cardio` (39), `workoutsperweek` (38), `goal` (36), `stretching` (34), `gymswitcher` (33), `workoutpreviewpicker` (28), `workoutduration` (28), `workoutexperience` (27), `weekstartday` (27), `gymedit` (27), `exercisevariability` (27)… |
| `com.fitbod.fitbod.workoutedit` | 823 | Workout editing UI. |
| `com.fitbod.fitbod.onboarding` | 575 | Account + plan onboarding. |
| `com.fitbod.fitbod.currentworkout` | 465 | Live workout session UI. |
| `com.fitbod.fitbod.db` | 382 | Room database: **115 DAOs**, 55 entities, migrations. Both `androidx.room` and `androidx.room3` are present in the manifest, so a Room 2 → Room 3 migration is in flight. |
| `com.fitbod.fitbod.exercisesets` | 372 | Set logging. |
| `com.fitbod.fitbod.nautilus` | 360 | **"Nautilus" is Fitbod's core-domain REST client** — see §8. **263 model classes** (DTOs). |
| `com.fitbod.fitbod.planworkouts` | 342 | Planning engine client. |
| `com.fitbod.api.mobileclient` | 337 | `BFFApi` (Backend-for-Frontend): 240 models, 96 client classes. |
| `com.fitbod.fitbod.metros` | 237 | "Metros" metrics service client. |
| `com.fitbod.fitbod.debug` | 233 | In-app debug menu. |
| `com.fitbod.fitbod.databinding` | 232 | **Generated by Android Data Binding** — proof that legacy XML + DataBinding is still in use. |
| `com.fitbod.fitbod.exercisefeedback` | 197 | RPE / "how did this feel?" feedback. |
| `com.fitbod.fitbod.customexercises` | 195 | Custom exercise CRUD. |
| `com.fitbod.fitbod.workouttab` | 186 | Main workout tab. |
| `com.fitbod.fitbod.eventqueue` | 186 | Offline event queue (upload once online). |
| `com.fitbod.fitbod.pastworkout` | 181 | Past workout views. |
| `com.fitbod.fitbod.gymprofile` | 174 | Gym equipment selection. |
| `com.fitbod.fitbod.optim` | **169** | **On-device optimization logic** — see §9. |
| `com.fitbod.fitbod.settings` | 167 | Settings. |
| `com.fitbod.fitbod.equipmentpicker` | 163 | Equipment picker. |
| `com.fitbod.fitbod.sharing` | 159 | Share a workout / referral links. |
| `com.fitbod.fitbod.bands` | 136 | **Resistance band inventory** (not heart-rate bands) — `BandComboFragment`, `BandComboViewModel`, `BandComboViewModelAssistedFactory` (Hilt `@AssistedInject`). |
| `com.fitbod.fitbod.postworkout` | 130 | Post-workout summary. |
| `com.fitbod.api.coach` | 117 | Coach service client (88 models, 27 client classes). |
| `com.fitbod.fitbod.bodycomp` + `bodycompcompose` | 131 | Body composition tracker (weight, body-fat, etc.). |
| `com.fitbod.fitbod.workoutinsights` | 112 | Workout insights. |
| `com.fitbod.fitbod.log` | 108 | Workout log. |
| `com.fitbod.api.gympulse` | 102 | Gym Pulse client ("how busy is my gym?"). |
| `com.fitbod.fitbod.login` | 95 | Login flow. |
| `com.fitbod.fitbod.exercisehistory` | 91 | Exercise history views. |
| `com.fitbod.daybreak.app` | 84 | Daybreak app-specific components. |
| `com.fitbod.fitbod.clubs` | 82 | Social clubs / groups. |
| `com.fitbod.fitbod.mobileclient` | 81 | Mobile client plumbing (headers, auth interceptor). |
| `com.fitbod.fitbod.healthconnect` | 80 | Health Connect bridge (see §8). |
| `com.fitbod.fitbod.savedworkouts` | 79 | Saved workouts. |
| `com.fitbod.fitbod.calibration` | 79 | **"Calibration"** — Fitbod's adaptive strength curve tuning per exercise/user. |

(Over 50 more smaller packages omitted: `blimp`, `coach`, `coachmarks`, `clubs`, `countdowntimers`, `circuits`, `charts`, `calendar`, `coroutines`, `wear`, `compoundbuttons`, `bottomsheetmenu`, `base`, `account`, `appsflyer`, `appupdate`, `autoimportworkout`, `benchmarks`, …)

### Daybreak design system

`com.fitbod.daybreak.*` — **157 classes** split roughly:

- `daybreak.app` (84), `daybreak.text` (19), `daybreak.theme` (15), `daybreak.viewcompat` (7), `daybreak.graphics` (4), `daybreak.generated` (5).
- Top-level components: `DaybreakButton*` (CompoundButton with `DaybreakButtonScope`, `DaybreakButtonState`, `DaybreakButtonType`, `DaybreakButtonAnimation`, `DaybreakButtonColorOverrides`), `DaybreakCheckboxKt`, `GlassIconButtonKt`, `HorizontalPagerIndicatorKt`, `AnimatedCounterKt` (with `Digit`), `OutlinedTextFieldKt`, `ShimmerKt`, `SurfaceBoxKt`, `CloseButtonKt`.
- Previews are included (`com.fitbod.daybreak.preview`).

This is Fitbod's internal Compose Multiplatform design system — intentionally decoupled from the `fitbod.fitbod.*` app code, built with KMM-style sharing, and bundles its own font family (Akkurat from Lineto, plus Comic Sans, which is almost certainly for a joke easter-egg preview).

## 7. Boot sequence (observed)

Manifest's Application class is `com.fitbod.fitbod.base.BaseApplication`, which extends **`Hilt_BaseApplication`** (Hilt generated). Its decompiled `onCreate()`:

```java
public void onCreate() {
    h.d(this);                                  // Hilt DI init
    instance = this;
    super.onCreate();                           // Hilt_BaseApplication.onCreate
    AnalyticsLogger.mAnalyticsLogger.h(
        this.mAppScope,                         // Hilt-injected app-wide CoroutineScope
        this.mIoDispatcher);                    // IO dispatcher
    registerActivityLifecycleCallbacks(this.mActivityLifecycleCallbacks);
    registerActivityLifecycleCallbacks(this.mPlanWorkoutsForegroundObserver);
    if (this.mKeyValueRepository.b(false)) {    // if enrolled in "plan layer"
        this.mPlanLayerEnrollmentAccessor.d();
    }
    this.mPlanWorkoutsStartup.b();              // kick plan-worker startup
    this.mWorkoutPreviewScheduler.k();          // schedule workout preview builds
    NautilusDailyWorker.INSTANCE…               // schedule daily Nautilus sync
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

## 8. Backend — a microservices constellation on `fitbod.me`

Harvested from DEX string tables. **Every service has a parallel `*.staging.fitbod.me` host.**

| Host | What it is |
|---|---|
| **`nautilus.fitbod.me`** | **Core-domain REST API.** 263 generated models + a `NautilusAPIInterfaceWrapper` with `searchExercises`, `searchExercisesWithAliases`, `searchCustomExercises`, `putWorkoutConfig`, `putWholeWorkout`, `putUserProfile`, `putUserInjury`, `putSavedWorkout`, `putSavedSetBreakdown`, etc. Named after the nautilus shell (progressive overload metaphor), not the fitness-equipment brand. |
| `mobile-api.fitbod.me` | The `BFFApi` (Backend-for-Frontend) — 240 models, 96 client classes, 30 top-level endpoints. Aggregates calls so the client makes one request per screen. |
| `coach.fitbod.me` | `CoachApi` — 88 models, 27 client classes. The AI "coach" service. |
| `pyserve.fitbod.me` | Python model-serving host — the ML/AI recommendation + plan-generation inference. |
| `gympulse.fitbod.me` | Gym Pulse — crowd-sourced "how busy is my gym?" data. |
| `billing.fitbod.me` | Subscription/billing service (distinct from Google Play Billing). |
| `blimp.fitbod.me` | In-app banners/announcements. `BlimpRepository.refreshBannersFromServer`. |
| `gate-keeper.fitbod.me` | Feature flag / gating / auth-token exchange. |
| `liftsnap.fitbod.me` | **"Liftsnap"** — `APIAutoImportWorkoutRequest/Response/Exercise/Measurement`. Imports a workout log via snapshot (likely OCR of a paper log or a competitor-app screenshot). |
| `linkvault.fitbod.me` | Deep-link / share-link service. |
| `metros.fitbod.me` | Metrics event ingestion. |
| `moe.fitbod.me` | (TBD — likely metrics or ops endpoint.) |
| `partnerio.fitbod.me` | Partner integrations. |
| `prism.fitbod.me` | Analytics "prism". |
| `app.fitbod.me`, `app-media.fitbod.me` | App assets + media (exercise photos / videos / thumbnails). |
| `shop.fitbod.me` | Merch store. |

### Health Connect bridge

`com.fitbod.fitbod.healthconnect.*` (80 classes): `FitbodToHCMapper` maps Fitbod's own exercise sessions into Health Connect's `ExerciseSessionRecord`; `HCBodyCompImporterRepository` pulls body-composition metrics *in* from Health Connect and turns them into `APIUserMetricRequest`s. Uses `HCEnabledHelper` as a feature-flag wrapper.

### Wear OS companion

`com.fitbod.fitbod.wear.*`: `MobileWearableService` (exported, so the watch app can connect), `MobileEventsSender`, `WearDataSender` ("ensureDataInitialized" at first connect).

## 9. On-device optimisation (`com.fitbod.fitbod.optim`)

The pieces of Fitbod's planning that run *locally*, not on `pyserve`:

- `WorkoutMuscleGroupsDeterminer` — figures out which muscles a workout actually targets.
- `WorkoutDetailsDeterminer` — derives workout details.
- `WorkoutCaloriesCalculator` (+ `_Factory`) — calorie estimation.
- `WeightRounder` — rounds target weights to plate increments / band combos.
- `WarmUpSetsGenerator` + `WarmUpCoolDownRoutineGenerator` — on-device warmup/cooldown generation.
- `optim.exerciseschemes` (15 classes) — the different scheme templates (e.g. pyramid, straight sets, drop sets).

The heavy lifting — personalised exercise selection, recovery balancing, progression — runs server-side on `pyserve.fitbod.me`; locally the client only does deterministic physics (weight math, calorie math, warmup rules).

## 10. Third-party SDKs

From manifest meta-data, Startup initializers, and DEX class inventory:

- **Hilt** (Dagger) — DI. Virtually every ViewModel is `*ViewModelFactory` / `*ViewModelAssistedFactory_Impl`, Hilt-generated.
- **Jetpack Compose + Compose Multiplatform** — UI. `androidx.compose.ui.tooling.PreviewActivity` present.
- **Android Data Binding** — `com.fitbod.fitbod.databinding` has 232 generated classes.
- **Room** — both `androidx.room` (v2) and `androidx.room3` (v3) multi-instance invalidation services declared — migration in progress.
- **OkHttp** — HTTP client (plus `PublicSuffixDatabase.list` asset and `PlatformInitializer`).
- **kotlinx.coroutines** — primary async model.
- **Glide** (image loading) with OkHttp integration.
- **Juul Kable** + **Juul Tuulbox Coroutines** — BLE for resistance-band / peripheral integration.
- **Firebase (full stack)** — Auth, Analytics, Analytics Connector, Messaging, Storage, **AppCheck** (API integrity — Fitbod's answer to Blast's Pairip), Crashlytics, Sessions, Installations, Datatransport.
- **Google Sign-In** + **androidx.credentials** (play-services credentials provider).
- **Google Play Billing v9.0.0** (declared in meta-data `com.google.android.play.billingclient.version`).
- **Facebook SDK** (login) — app id and client token from resources.
- **Branch.io** (deep linking) — prod key `key_live_gntTrPWOEC900sqSlG965mfjqto26uiW`, TestMode=false.
- **Iterable** (marketing / email / in-app messaging + push) — API key `6207bb4cf6ac457fa065e0069908ce15`. Ships Inbox screens (`IterableInboxActivity`, `IterableInboxMessageActivity`).
- **AppsFlyer 6.18.0** (install attribution) — database `afpurchases.db`.
- **Sentry (Android + NDK)** — DSN embedded in manifest: `https://9a30211f317e84ba082b7274c8a57efe@o380760.ingest.us.sentry.io/4509204707082240`, auto-init off (manual init), traces sample rate **1.0**, with `attach-screenshot=true` and `attach-view-hierarchy=true` on crash.
- **Health Connect SDK** (androidx.health.platform).
- **AndroidX WorkManager**.
- **androidx.profileinstaller** + baseline profile.

## 11. Keys and secrets embedded

All are public client-side values — access control sits in Firebase Security Rules / AppCheck / server-side auth. Listed for completeness:

| Resource | Value |
|---|---|
| `app_name` | `Fitbod` |
| `project_id` | `fitbod-f9767` |
| `google_app_id` | `1:215898486322:android:cc164b4fb47f3494216e2b` |
| `google_api_key` | `AIzaSyBZkoS1BOO-XPtTtXYrBv4cnHi7YUvGxAo` |
| `google_storage_bucket` | `fitbod-f9767.appspot.com` |
| `gcm_defaultSenderId` | `215898486322` |
| `default_web_client_id` | `215898486322-b2aeslnf1sm8qqln0n4q5r851k599fl1.apps.googleusercontent.com` |
| `branch_app_id` | `key_live_gntTrPWOEC900sqSlG965mfjqto26uiW` |
| `iterable_api_key` | `6207bb4cf6ac457fa065e0069908ce15` |
| Sentry DSN | `https://9a30211f317e84ba082b7274c8a57efe@o380760.ingest.us.sentry.io/4509204707082240` |

Facebook `ApplicationId` + `ClientToken` are present in `strings.xml` under `facebook_server_client_id` / `auth_facebook_server_client_token` (same public-by-design status). No Stripe, RevenueCat, OneSignal, or ML Kit keys were found — Fitbod uses **Play Billing directly** for subscriptions (no RevenueCat), and **Iterable + Firebase Messaging** for push (no OneSignal).

## 12. Architecture summary

Fitbod 8.45.0-0 is a **large native-Android application** written in Kotlin, built with **Hilt** for DI, **Room** (2→3 migration mid-flight) for the local database, **OkHttp + a hand-generated Retrofit-style multi-service client** against a constellation of ~15 `fitbod.me` microservices, and a **hybrid UI** of **Jetpack Compose + Compose Multiplatform + legacy Fragments/XML/DataBinding** behind an internal design system called **Daybreak** that it treats as a separate library (own fonts, own package, own resources bundle). The data layer alone has **669 repositories and 344 sync managers**, feeding an offline-first model backed by a Room SQLite DB; an in-app **event queue** replays mutations when connectivity returns.

Features identifiable by package size and name: the **"My Plan" generator** (1,014 classes across goal, training split, workouts-per-week, focus exercises, injuries, cardio, stretching, gym switcher/edit, workout duration, workout experience, variability, week-start day), **current-workout logging**, **custom exercises**, **gym equipment picker**, **resistance-band inventory** (BLE via Juul Kable), **Gym Pulse** (busy gyms), **body composition**, **workout insights**, **calibration** (adaptive strength tuning), **clubs** (social), **coach marks / coaching**, **Liftsnap** (auto-import a workout from a snapshot), **Health Connect** both ways, **Wear OS companion**, **widgets** are *not* present (contrast Hevy).

All mutable backend endpoints are first-party (`*.fitbod.me`, prod and staging) rather than Firebase documents; Firebase is used for Auth, Analytics, FCM, Storage, Crashlytics, Sessions, and especially **AppCheck** as the API-integrity gate — Fitbod's equivalent to Blast's Pairip integrity wrapper, but implemented inside Firebase rather than as a Play automatic wrapper.

## 13. Three-app comparison

| | **Hevy 3.6.2** | **Blast 4.12.0** | **Fitbod 8.45.0-0** |
|---|---|---|---|
| Package | `com.hevy` | `com.madmustachecompany.workoutapp` | `com.fitbod.fitbod` |
| Framework | **React Native (Expo SDK 58) + Hermes 99** | **React Native (bare, New Architecture) + Hermes 98** | **Native Kotlin + Jetpack Compose + CMP** |
| Classes (total / authored) | 17,333 / **131** | 20,895 / **7** | **27,872 / ~13,774** |
| DI | — | — | **Hilt** |
| DB | 22 custom native bridge modules incl. SQLite `WorkoutStorage`, filesystem JSON `BigStorage` | None (MMKV + Firebase from JS) | **Room 2 → Room 3** migration, 115 DAOs |
| Backend | REST `api.hevyapp.com` | Firebase project `strong-as` (heritage of Mad Mustache's Strong app) | **Microservices** `*.fitbod.me` (nautilus, mobile-api, coach, pyserve, gympulse, billing, blimp, gate-keeper, liftsnap, linkvault, metros, moe, partnerio, prism, shop) + Firebase Auth |
| Push | FCM | FCM + OneSignal + Notifee | FCM + Iterable |
| Error tracking | Sentry | Sentry + NDK | Sentry + NDK + screenshots + view-hierarchy |
| Subs | RevenueCat + Stripe | RevenueCat + Stripe (web paywall) | **Play Billing direct** |
| Analytics | Amplitude, Adjust, Branch, Mixpanel, Intercom, SendBird | Firebase Analytics | Firebase Analytics + AppsFlyer + Branch |
| Integrity | — | **Pairip** LicenseCheck (Google Play automatic) | **Firebase AppCheck** |
| Wearables | **Wear OS** + BlockStore + HealthConnect | HealthConnect only | **Wear OS** + Health Connect + **Juul Kable BLE** (resistance bands) |
| Widgets | **10 Jetpack Glance widgets** | 0 | 0 |
| Image/photo editing | img.ly PESDK/VESDK | — | — |
| Barcode scanning | — | ML Kit (ships TFLite models) | — |

**Hevy and Blast are both React Native / JS-centric products with thin (Hevy) to vanishing (Blast) native layers. Fitbod is a full native Android codebase at an order-of-magnitude different scale, with its own design system, its own microservices backend, and on-device optimisation logic — much more "Android app engineering" than "React Native app in a shell".**

## 14. What this report does not cover

- **No runtime capture**, no network trace, no device run. Observations are of the shipped bytes only.
- **No mapping.txt / deobfuscation key** — non-`com.fitbod.*` identifiers come back obfuscated (single-letter method names in some generated classes).
- **`*.so` native libraries ship in per-ABI split APKs**, not in this base. Stock Sentry NDK, Kable BLE, SQLite, and Firebase native binaries are assumed unchanged.
- **The Python ML model served from `pyserve.fitbod.me`** is server-side and invisible to the client. The client only ships deterministic physics (weight rounding, calorie math, warmup rules).
- **Firebase Security Rules / AppCheck policies / backend auth** are server-side and not observable.
