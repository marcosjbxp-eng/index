# Hevy APK — Static Analysis Report

**Tool:** REA 7.2.0 + jadx-headless-mcp 0.8.0 + hermes-dec 0.1.8 (static only, APK never executed).
**File:** `Hevy.apk` (73.8 MiB) · sha256 `1e2b0ee0ed792cb3c0167587003a21a2939b60e3927dee7a39d3ba7a5c2744d2`.

**How to read this report.** Statements come from the shipped APK (manifest, DEX classes, resources, strings) unless marked:

- **[Inferred]**: deduced from names or context, not confirmed in code.
- **[Unknown]**: could not be determined from the APK.

Runtime behaviour was not observed. Keys and tokens are masked. "Module N" is the Metro module number in the decompiled JavaScript bundle, so a claim can be checked again.

## 1. Identity

| Field | Value |
|---|---|
| Package | `com.hevy` |
| Version name | 3.6.2 |
| Version code | 3,533,118 |
| Build type | release (not debuggable) |
| Flavor | production |
| min SDK / target SDK | 32 / 36 |
| compileSdk | 37 (Android 17 codename) |
| JS engine | **Hermes** (bytecode version 99) |
| Framework | **React Native + Expo SDK 58**, New Architecture (Fabric/TurboModules) enabled |
| Main RN component | `Hevy` |
| iOS bundle id (from `app.config`) | `com.hevyapp.hevy` |
| Expo EAS project | `447faa45-5117-46b0-98a8-863deae6c626` (owner `hevy-organization`) |
| Sentry ProGuard UUID | `f88ff346-0d98-3ba1-9e22-e98ea86e6e46` |

## 2. Signing

Both APK Signature Scheme **v2 and v3** are present (v1 absent, v3.1 absent). Both carry one signer, same certificate:

- Subject/Issuer: `CN=Android, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
- Serial: `8149B9EF0AF264F1963AFB1953A38C24378014ED`
- Validity: 2019-04-06 → 2049-04-06
- SHA-256 fingerprint: `add9aa0d804a1a14a04119d44fa7cb4cc229c86322991eda526f5455d11580ef`
- Digest algorithm: SHA-512, matches APK (OK)

This is the hallmark of **Google Play App Signing**: Google holds the production key and resigned the APK on upload, so what you see on disk is Google's cert, not the developer's. Normal for any app shipped through Play.

## 3. Archive layout

- **3 DEX files** (`classes.dex` 8.6 MB, `classes2.dex` 8.3 MB, `classes3.dex` 2.1 MB), total **17,333 classes**
- **No `.so` native libs in this APK** — the manifest declares `android:requiredSplitTypes="base__abi,base__density"`, so architecture libs (Hermes, React Native, Sentry NDK, SDKs, etc.) ship in separate split APKs (`config.arm64_v8a.apk`, `config.armeabi_v7a.apk`, …). This base alone will not install.
- **`assets/index.android.bundle`** — 27 MB Hermes bytecode. The app logic (screens, business rules, API calls) lives here; see §9.
- **`assets/app.config`** — Expo config.
- **`assets/widgetPreviewData.json`** — demo data shown in the widget config preview.
- **`assets/sentry-debug-meta.properties`** + **`sentry-external-modules.txt`** — Sentry's ProGuard UUID and 343 tracked AndroidX/Gradle deps.
- **`assets/pesdk_license`**, **`assets/vesdk_license`** — img.ly PhotoEditor / VideoEditor SDK licenses.
- `res/`, `resources.arsc` — 3,822 Android resources; baseline profile under `assets/dexopt/`.

## 4. Permissions (41)

Grouped:

- **Health**: `health.READ_WEIGHT`, `health.WRITE_WEIGHT`, `health.READ_BODY_FAT`, `health.WRITE_BODY_FAT`, `health.WRITE_EXERCISE`, `health.WRITE_HEART_RATE`, `health.WRITE_TOTAL_CALORIES_BURNED` — Android Health Connect.
- **Networking**: `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`.
- **Notifications & scheduling**: `POST_NOTIFICATIONS`, `POST_PROMOTED_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `FOREGROUND_SERVICE_CONNECTED_DEVICE`, `DETECT_SCREEN_CAPTURE`.
- **Location & activity**: `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION` (declared twice, second pair gated to Bluetooth scanning; the JS uses the position to sort nearby gyms, modules 3168 and 3170), `ACTIVITY_RECOGNITION`.
- **Bluetooth** (heart-rate sensors: the app looks for the standard Heart Rate service `180D`, modules 3446–3460): `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`.
- **Camera & biometrics**: `CAMERA`, `USE_BIOMETRIC`, `USE_FINGERPRINT`.
- **Storage**: `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, `DOWNLOAD_WITHOUT_NOTIFICATION`.
- **Social / sharing**: `READ_CONTACTS`.
- **Billing / ads / FCM**: `com.android.vending.BILLING`, `com.android.vending.permission.BIND_GET_INSTALL_REFERRER_SERVICE`, `com.google.android.gms.permission.AD_ID`, `com.google.android.c2dm.permission.RECEIVE`.
- **App-private**: `com.hevy.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.

Package `<queries>` elements expose which other apps Hevy looks up on the device (for share/deeplink): Health Connect (`com.google.android.apps.healthdata`), Facebook, Instagram, TikTok (international + US `musically`/`trill`), Strava, Snapchat, ChatGPT, Google Maps, Facebook Lite, plus intent queries for in-app billing (Play + BillingOverride companion), Chromium Payment Request, Camera Extensions.

## 5. Components (84 declared)

| Kind | Count | From Hevy | Notes |
|---|---|---|---|
| Activities | 23 + 1 alias | `MainActivity`, `PermissionsRationaleActivity`, 5 widget config activities | Rest come from img.ly (CameraPreview/PhotoEditor/VideoEditor + RN wrappers), RevenueCat Amazon/simulated, Glance action trampolines, Google Play billing proxies, GoogleSignIn, Play Core, TikTok OpenAuth. |
| Services | 17 | `HevyFirebaseMessagingService`, `TimerNotificationService` (foreground, type = `specialUse\|connectedDevice`), `WearListenerService` | The rest are AndroidX WorkManager, Glance, CameraX, ML Kit, Firebase components, Room invalidation, Google Sign-In revocation, datatransport. |
| Receivers | 29 | 10 widget receivers, `TimerExpiredReceiver`, `NotificationActionReceiver`, `HevyFirebaseMessagingReceiver` | Rest are WorkManager / Glance / Google Datatransport / Adjust / Amazon IAP / Firebase IID / Profile Installer. |
| Providers | 14 | `ShareStoriesFileProvider` (two auths), `imagepickerprovider`, `rnshare.fileprovider`, `provider`, `fileprovider`, `FileSystemFileProvider` | Startup Initialization + Sentry (Init, Performance, NdkPreload) + Firebase Init + ML Kit Init + Adjust lifecycle + img.ly auto-init. |

The one non-widget **main exported activity** is `com.hevy.MainActivity` (the React Native host). `WearListenerService` is also exported (receives Wear OS `MESSAGE_RECEIVED` events). `HealthDataSdkService` is exported (Health Connect SDK contract).

### Home-screen widgets (10)

Built with **Jetpack Glance / Compose**, each has its own `*WidgetReceiver` and most have a `*WidgetConfigurationActivity`:

`StreakWidget`, `RestWidget`, `CalendarStatsWidget`, `WeeklyStatsWidget`, `DayRoutineWidget`, `LastRoutinesWidget`, `LastWorkoutsWidget`, `CalendarWidget`, `QuickAccessWidget`, `ChartWidget`.

Shared infra under `com.hevy.widgets.*`: `BaseWidgetReceiver`, `BaseWidgetActivity`, `WidgetStore`, `WidgetData`, `Themes`, `Deeplinking`, `UserWeightUnit`, `SimpleRoutine`, `WorkoutDayStats`, `ChartWidgetUtils`.

## 6. Native (Kotlin/Java) classes authored by Hevy — 131 of 17,333

The rest (99 %) is React Native core, Expo, Facebook libs, AndroidX, Google Play Services, ML Kit, Firebase, Sentry, Adjust, RevenueCat, img.ly PE/VE SDK, Glide, OkHttp, Retrofit, Kotlin stdlib, etc.

Hevy's own packages:

- `com.hevy` (38 classes) — React Native bridge modules, `MainActivity`, `MainApplication`, lifecycle receivers.
- `com.hevy.components.nativebottomtabs` (9) — custom native bottom-tabs ViewManager/ReactView and its events.
- `com.hevy.healthconnect` (3) — Health Connect integration.
- `com.hevy.notifications` (5) — FCM service + receiver, local-notification worker + expired receiver, `NotificationsModule`.
- `com.hevy.services` (5) — `TimerNotificationService` (foreground timer) and `WearListenerService` with helpers.
- `com.hevy.widgets.*` (71) — all 10 widgets + shared Glance/Compose infrastructure.

## 7. The 22 native modules Hevy exposes to its JS/React Native side

From `com.hevy.HevyReactPackage.createNativeModules`:

| Java class | JS name | What it does (observed) |
|---|---|---|
| `ShareStories` | — | Share workouts/stories through system picker. |
| `HevyDeviceInfoModule` | — | Device metadata. |
| `TimerNotificationModule` | — | Rest-timer foreground notification bridge. |
| `UuidModule` | — | UUID generation. |
| `NotificationsModule` | — | Local notifications; also handles push-notification launch intent. |
| `BigStorageModule` | `BigStorage` | Large JSON blobs persisted via `FileUtils.storeJson/fetchJson` under `getDir("BigStorage")`. |
| `WorkoutStorageModule` | `WorkoutStorage` | Workout CRUD; backed by **SQLite** (`WorkoutStorageModule$WorkoutStorage`). Has a one-shot migration from `workouts.json` → SQLite. Writes are dispatched on a background `Thread`. |
| `MediaUtils` | — | Media helpers. |
| `WearOSConnectorModule` | `WearOSConnector` | Connect/disconnect paired watch, detect devices with and without Hevy, send/receive messages over Google Wearable MessageClient channels. Emits `onWatchMessageReceived` back to JS. Opens Play Store on `market://details?id=com.hevy` for devices missing the companion. Special-cases path `/external_audio_outputs` → responds with `/external_audio_outputs_response`. |
| `HealthConnect` | `HealthConnect` | See §8. |
| `NavigationBarModule` | — | System nav-bar color/mode. |
| `SoundsModule` | — | Sound playback. |
| `WidgetModule` | `WidgetModule` | JS pushes widget data; module persists through `WidgetStore.persistPreferences` and triggers widget reloads via Glance. |
| `QuickActionsModule` | — | App-shortcut quick actions. |
| `NetworkTypeModule` | — | Current network type. |
| `AppLogBridgeModule` | — | App log bridge; see `AppLog.flushAppLog`. |
| `SettingsModule` | — | Settings. |
| `WidgetStatusModule` | — | Widget readiness. |
| `SplashScreenModule` | — | Native splash dismissal (also overlaid from `MainActivity.showSplashOverlay()` / `dismissSystemSplashImmediately`). |
| `MemoryDebugModule` | — | Memory debug. |
| `RNRestartModule` | — | Restart the JS runtime. |
| `BlockStoreModule` | `BlockStore` | Google **BlockStore** `store(key, value)` / `retrieve(key)` / `isAvailable`, used for the saved-accounts list and the Apple sign-in e-mail (see §9). |

**View managers:** one — `NativeBottomTabsViewManager`.

## 8. Data layer

### Local on-device storage

- **Workouts:** SQLite through `WorkoutStorageModule`. Background `Thread`-dispatched writes. CRUD surface exposed to JS: `storeWorkouts`, `fetchWorkouts`, `deleteWorkouts`, `clearWorkouts`, `runWorkoutsDataToSQLiteMigration`.
- **Large JSON values:** `BigStorageModule` ↔ `FileUtils.storeJson/fetchJson` under `context.getDir("BigStorage", 0)`. Migration from legacy `<dataDir>/workouts.json` is still present.
- **MMKV / MMKV-like preferences** (observed in `com.hevy.widgets.WidgetStore.persistPreferences` + Jetpack `DataStore` indirectly through Glance's `GlanceAppWidgetManager`) — widgets read the JSON blob JS pushes into them.
- **Google BlockStore** — `BlockStoreModule` wraps `com.google.android.gms`'s `BlockstoreClient.storeBytes` / `retrieveBytes`. The JS stores the saved-accounts list and the Apple sign-in e-mail there (see §9).

### Sync / network

The JS bundle uses **`https://api.hevyapp.com`** as its REST backend; the sync and the endpoints are in §9. It also references `web.hevyapp.com`, `help.hevyapp.com` — Zendesk —, `hevycoach.com` for the coach product, `hello@hevyapp.com` as support email. CloudFront distributions `d2l9nsnmtah87f.cloudfront.net` and `da08ctfrofx1b.cloudfront.net` carry media/images.

### Health Connect (`com.hevy.healthconnect.HealthConnect`)

Fields include maps of cardio `ExerciseType`s, indoor exercise set, permission map, a Kotlin coroutine `scope`, and a mutex for route reads.

Methods (names unobfuscated):

- Availability / permissions: `checkHealthConnectAvailability`, `checkPermissions`, `requestPermissions`, `openHealthConnectSettings`.
- Read path: `fetchCardioWorkouts(offsetDays, lookbackDays?, limit, Promise)` → iterates Health Connect `ExerciseSessionRecord`s; `fetchCardioWorkoutDetails(id, …)`; internal `readAllRecords`, `readHeartRateSamples`, `readRoute` (location points), `fetchDistanceMeters`.
- Change tracking: `getChangeToken`, `persistChangeToken`, `generateNewChangeToken`, `updateMeasurementChangeToken` — Health Connect's changes-token API.
- Write path (writes gated by SDK ≥ 26): `writeWorkout(start, end, title, notes, Promise)`, `writeMeasurement(type, value, …)`, `writeHeartRateRecord(start, end, samples, …)`, `writeTotalCaloriesRecord(start, end, kcal, …)`.
- Permission UI: launched via `MainActivity.healthConnectPermissionLauncher` (set of permission strings) and `healthConnectRouteLauncher` (per-route exercise session id).

### Wear OS (`WearOSConnectorModule` + `WearListenerService`)

- Node discovery: `getConnectedDevices()`, `getDevicesWithApp()`, `getConnectedDevicesWithApp()`, `detectDevicesWithoutApp()`.
- Pairing / launching: `connectPairedWatch`, `launchAppOnWear`, `openInPlayStore` (falls back to Play Store on watches without the Hevy companion).
- Messaging: `sendMessage(path, data, Promise)` → `MessageClient.sendMessage`; `receiveMessage(path, data, sourceNodeId)` → emits `onWatchMessageReceived` to JS via `RCTDeviceEventEmitter`.
- Picks a single best watch node id via `pickBestNodeId(Set<Node>)`.
- Service `WearListenerService` is exported and listens for `com.google.android.gms.wearable.MESSAGE_RECEIVED` so an incoming watch message can wake the app.

### FCM push

- `HevyFirebaseMessagingService` (internal service) processes messages.
- `HevyFirebaseMessagingReceiver` (exported, `com.google.android.c2dm.intent.RECEIVE`, permission `com.google.android.c2dm.permission.SEND`) is the delivery entry point.
- `NotificationsModule.handlePushNotificationLaunch(getIntent())` is called from `MainActivity.onCreate` so a push that cold-starts the app routes through JS.

### Timer notification

`TimerNotificationService` is a foreground service of type `specialUse|connectedDevice` (declared on API 34+). `MainActivity` binds to it via a `ServiceConnection`, and `TimerNotificationModule` bridges start/pause/cancel from JS. A debouncer (`g16 sendMessageToServiceDebouncer` guarded by a `ReentrantLock`) coalesces IPC. `TimerExpiredReceiver` fires when the alarm goes off.

### Billing

- Google Play Billing (`com.android.billingclient.api.ProxyBillingActivity` + V2) — primary.
- Amazon IAP (`com.amazon.device.iap.ResponseReceiver`, `com.revenuecat.purchases.amazon.purchasing.ProxyAmazonBillingActivity`) — RevenueCat's Amazon adapter is bundled.
- Orchestrator: **RevenueCat**, configured in JS (module 1772). The API also has Paddle routes (`/user/paddle_urls`, `/user/paddle_plan`) for subscriptions paid through Paddle.
- Chromium Payment Request support declared via `<queries>` (`org.chromium.intent.action.PAY`, `IS_READY_TO_PAY`, `UPDATE_PAYMENT_DETAILS`).
- Simulated-store surface for RevenueCat testing: `SimulatedStoreErrorDialogActivity`.

## 9. How the app works (decompiled JavaScript)

The Hermes bundle was decompiled in full: about 6,600 modules and 61,186 functions. Variable names are lost, but function names, object keys and texts are readable. hermes-dec marks bytecode 99 as not formally supported and could not resolve some closure registers, so the main claims below were read in context, and a few were checked in the bytecode.

### Where the workouts go
Hevy is an **account-based app with its own server**. The phone keeps a copy in SQLite, but the history is sent to `api.hevyapp.com`.

1. A finished workout is put in a local queue (`WORKOUTS_TO_SAVE_KEY`, module 3157).
2. The queue is sent one workout at a time with `POST v2/workout`. A 409 answer (conflict) is not treated as an error: the workout leaves the queue.
3. A workout that fails to send stays in the queue, so training offline works.
4. Other changes come down through `POST workouts_sync_batch`, which answers with `updated` and `deleted` workouts and a new `updated_at`. Routines use `routines_sync_batch`.

### API (module 1071)
Axios client, 20 s timeout. Each request carries an app key (`x-api-key`, the same for everyone, masked here) and the app version, build and platform. Login gives an access token and a refresh token, renewed at `auth/refresh_token` (module 1686).

| Area | Examples |
|---|---|
| Account | `login`, `signup`, `login_google`, `login_apple`, `user/account`, `DELETE user`, `auth/session` |
| Training | `v2/workout`, `routine`, `routine_folder`, `custom_exercise_template`, `body_measurements`, `import_data` |
| Trainer | `hevy_trainer/v3/program`, `hevy_trainer/user_preferences` |
| Social | `feed_workouts_paged`, `follow`, `block`, `workout/like/`, `workout_comment`, `exercise_leaderboard/` |
| Live workouts | `live_workouts`, `live_workout_comment`, `live_workout_viewer` |
| Gyms | `gyms/search`, `gyms/popular`, `gyms/visited`, `gyms/profile/…` with leaderboards |
| Hevy Coach | `client_invites`, `clients_program`, `/messages`, `/chat/presigned_url` |
| Contacts | `contact_info`, `request_verification_sms`, `get_users_from_contacts`, `user_contacts` |
| Connected apps | `strava_auth`, `/oauth/client/`, `/oauth/connected_apps`, `link_with_gympass` |

Other servers in the app's configuration (module 1072): `import-workout-data.herokuapp.com` (imports), `cue-push.herokuapp.com` (Cue, see below) and a WebSocket for the coach chat.

### ChatGPT and Claude
The user can connect Hevy to ChatGPT or Claude. The access is granted through Hevy's own OAuth, and the app's text says the assistant can analyse the training and save routines to the account. There is also a "Send to AI" button that copies a workout as text and opens ChatGPT or Claude with it (modules 3240, 4324).

### Hevy Trainer (program generator)
The generator (modules 3109–3126) is **code with rules, running on the phone**. No AI service or model was found in it. The finished program is then saved on the server.

- **Input:** goal, level, equipment, days per week, split, focus muscles, injuries, excluded exercises, sex and variety.
- **Rules:** sets, repetitions, rest times and exercise priorities come from a table inside the app (module 3146), checked at start (module 3147).
- **Exercises:** only from Hevy's own library; custom exercises are filtered out.
- **Cycle:** 6 weeks. With deloads turned on, a 7th week is added, with weights at 60%.

**Weight for the next session** (module 3121), from the normal sets of the last one:

| Last session | Next weight |
|---|---|
| Fewer sets than planned | Same |
| All sets at the top of the repetition range | +5% (if the sets had different weights: the heaviest one) |
| All sets below the bottom of the range | −5% |
| Anything else | Same |

The result is rounded to what the user's equipment allows: plates and bars, dumbbell pairs or machine steps (module 3116). The first weight is a share of the recent 1RM, from 60% (12–20 reps) to 80% (4–6 reps). Exercises without weight move along a ladder of repetition ranges, from 4–6 to 25–30 (module 3123).

A **plateau** is flagged when the 1RM did not rise over 2 records for beginners, or 4 for others with a strength or muscle goal (module 3126).

### Formulas
- **1RM:** weight ÷ a fixed percentage per repetition count (1 rep = 100%, 5 = 89%, 10 = 75%; above 30 reps = 50%). Not Epley or Brzycki.
- **Calories:** `minutes × 5.6`, the same for everyone. It is used when saving a workout to Health Connect (module 5011).
- **Streak:** weeks in a row with at least one workout.

### Free plan limits

| Feature | Free | Where it was seen |
|---|---|---|
| Routines | 4 | Texts of the app |
| Custom exercises | 7 | Texts and code (module 5409) |
| Graph history | 3 months | Texts and code (module 6062) |
| Body measurements | Some types only | Texts |
| Warm-up calculator | Pro only | Code (module 3836) |

Logging workouts is unlimited. Whether the server also enforces these limits is **[Unknown]**.

### Privacy: what is collected

| Data | Goes to | Control |
|---|---|---|
| Usage events (module 1693) | Amplitude | "Usage analytics" setting. A migration (module 3536) turns it **on** for accounts with no choice stored |
| Crash reports with the username and a screenshot | Sentry | Same setting |
| Advertising ID and Adjust ID (modules 3511, 3512) | Adjust and Hevy | Marketing option, **off** unless the user turns it on |
| Language, platform, app version, time zone, a security id, network type | Hevy | None found |
| Contacts: **all phone numbers and e-mails** in the address book (module 3325) | Hevy | Only after the contacts permission and turning the sync on. Names are not sent. No hashing was found in this code |
| Username, workout and routine counts, Pro status, followers | Cue (module 3185) | Not checked |
| Heart rate and calories of a workout | Hevy | Private or public, chosen per workout |

- **Finished-workout event:** carries the exercise names, volume, duration, number of sets, time of day and the gym's name.
- **Amplitude profile:** includes the username, user id, sex, birth year, country, goal, experience and number of contacts on Hevy.
- **Health consent:** the app asks for consent to use health data and states that it does not sell it.

### Account on a new phone
Google BlockStore keeps the list of **saved accounts** (user id, username, picture and a `secret` that allows a new login) and the e-mail of the Apple sign-in (modules 1554, 3442). The access tokens themselves are saved in AsyncStorage (module 1690), which is not encrypted by the app.

### Live workouts
An experimental option. When it is on, the workout in progress is sent to the server as it changes, and friends can watch, like and comment.

## 10. App boot sequence (observed from decompiled code)

`com.hevy.MainApplication.onCreate()`:

1. Logs `"MainApplication.onCreate() enter"`.
2. `super.onCreate()` (React Native host via `ReactApplication`).
3. Initializes native loader: `SoLoader.o = OpenSourceMergedSoMapping`; `SoLoader.init(this, 0)`.
4. Picks a performance-tier strategy by an enum `ny.b` (three cases — probably low/mid/high-end classification) into `nq9.a` (a feature-gated environment).
5. Fetches an `Application`-scope initializer list (`dw.a`) by iterating `v44.a.a()` (looks like a plugin/registry) and running `.e()` on each.
6. Logs `"MainApplication.onCreate() ok"` and calls `AppLog.INSTANCE.flushAppLog`.
7. Any `IOException` is swallowed and passed to `c61.d(e)` (likely Sentry).

`com.hevy.MainActivity.onCreate(savedInstanceState)`:

1. `showSplashOverlay()` — custom overlay on top of system splash.
2. `gg3.b(this)` — androidx `SplashScreen.installSplashScreen()`-style helper.
3. `super.onCreate(null)` with a **null** `savedInstanceState` (common RN pattern to avoid state restoration into the JS tree).
4. `f9d.a(getWindow(), false)` — WindowCompat `setDecorFitsSystemWindows(false)`.
5. `instance = this` (held as a static field).
6. If `SDK_INT ≤ 29`, sets `SOFT_INPUT_ADJUST_RESIZE` to work around older keyboard behavior.
7. `NotificationsModule.INSTANCE.handlePushNotificationLaunch(getIntent())` — reads notification launch extras.
8. `AppLog.INSTANCE.flushAppLog(this)`.

The RN host is built by Expo's React Native modules (the `getReactNativeHost()` override in `MainApplication` is a stub that throws — the real host is wired by Expo via the superclass).

## 11. Third-party SDKs present

From the bundle's string table and manifest components (not exhaustive):

- **Analytics / attribution:** Amplitude (US + EU) and **Adjust**. Amplitude session replay appears in the strings, but its use was not confirmed. The names Mixpanel, Kochava, PostHog, AppsFlyer, mParticle, Airship and Intercom appear only as user-id fields, which match RevenueCat's integration fields **[Inferred]**; they are not evidence that Hevy uses those SDKs. No evidence was found for Branch.
- **Error / observability:** Sentry (JS SDK + Android SDK + NDK). Its replay code is included, but the app's Sentry setup (module 3509) sets no replay rate; its DSN is in the bundle (masked). A second Sentry host, `o447951.ingest.sentry.io`, appears with the same key in Blast, so it probably belongs to a shared library **[Inferred]**.
- **Billing / subs:** **RevenueCat** (Google + Amazon). The `js.stripe.com` references probably come from RevenueCat's web checkout **[Inferred]**.
- **Auth:** Google Sign-In (OAuth client id `373742264955-…` (masked)), Apple Auth, Facebook SDK, TikTok OpenAuth.
- **Community / support:** Zendesk (`hevyapp.zendesk.com`; the app loads its FAQs from there). No evidence was found for SendBird.
- **Imagery:** img.ly PhotoEditor SDK + VideoEditor SDK, Glide, CameraX, ML Kit Vision (barcode + common).
- **Google services:** Firebase Messaging / Installations / Datatransport, Google Maps API (`com.google.android.geo.API_KEY` meta-data placeholder), Google Play Services Wearable, BlockStore, Health Connect.
- **Affiliate program:** a link to the Everflow sign-up page (`hevyapp.everflowclient.io`).
- **In-app messages / push:** Cue (`cue-push.herokuapp.com`).

**Keys in the bundle (masked):** the Hevy app key, the RevenueCat public key, the Amplitude, Cue and chat keys and the img.ly license. An earlier version of this report said that no RevenueCat key was present; that was wrong. Keys like these are expected in a client app, and anyone with the APK can read them, so they do not protect the server by themselves.

## 12. Security posture (static only)

- `debuggable=false` (BuildConfig).
- `DETECT_SCREEN_CAPTURE` permission is declared → the app opts into screen-capture detection callbacks.
- `USE_BIOMETRIC` and `USE_FINGERPRINT`: no app lock was found. The keychain library that uses them is imported only by the data migrations (module 3536). In Hevy's own code, "biometrics" means heart rate and calories.
- ProGuard/R8 **is enabled**: 90 %+ of non-`com.hevy.*` type/method/field names in the DEX are already single-letter obfuscated (seen inline: `vf`, `jz1`, `op7`, `hf2`, `cef`, `qba`, etc.). A `mapping.txt` would make further Java-side decompilation human-readable.
- All of Hevy's own code paths run on the main process; no `android:process` overrides on any component.
- No `android:usesCleartextTraffic` override in the parts of the manifest extracted so far (default is `false` on target SDK 36). HTTP endpoints referenced in the JS bundle (`http://hevy.com`, `http://fb.me`, `http://help.dottoro.com`) are marketing/help links, not API endpoints.
- BlockStore holds a `secret` per saved account, so someone who restores the user's Google backup on another phone may be able to log in to Hevy **[Inferred]**. This is the purpose of the feature, not a bug.

## 13. What was not examined and would need more work

- **Server behaviour**: only the client's side of the API was read. Validation, access rules and how long data is kept are unknown.
- **hermes-dec limits**: some closure registers and class bodies were not resolved. Not every module was read; the focus was sync, trainer, formulas, limits, privacy and account.
- **Native `.so` libraries** ship in the ABI split APK, not this base. The analysis above assumes stock React Native / Hermes / Sentry NDK / Adjust / RevenueCat binaries.
- No **deobfuscation mapping (`mapping.txt`)** was supplied, so classes outside `com.hevy.*` show one-letter names in decompiled bodies.
- No **runtime network capture**: request paths and fields come from the code. What is really sent was not observed.
- Health Connect, Wear OS, FCM, BlockStore, Timer service were read from DEX only; message formats and SQLite tables were not extracted.

## 14. One-line architectural summary

Hevy 3.6.2 is an **Expo (SDK 58) React Native app built on the New Architecture (Fabric + TurboModules + Hermes)**, with a thin Kotlin/Java layer (131 classes) that exposes 22 bridge modules for workout storage (SQLite), large-blob storage, Google Health Connect, Google Wear OS, Google BlockStore, Firebase push, 10 Jetpack Glance home-screen widgets, a foreground rest-timer service, and system plumbing (quick actions, splash, notifications, nav bar). The logic lives in the 27 MB Hermes bundle: it keeps workouts locally, syncs them with Hevy's server, and generates training programs on the phone with fixed rules. It talks to **`api.hevyapp.com`** and third-party services (Amplitude, Sentry, Adjust, RevenueCat, Cue, Zendesk).

---

The raw REA outputs were kept only in a temporary session folder and are not in this repository.
