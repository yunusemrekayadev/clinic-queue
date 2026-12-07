# Clinic Queue

[![Flutter CI](https://github.com/yunusemrekayadev/clinic-queue/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/clinic-queue/actions/workflows/ci.yml)

Clinic Queue lets a patient follow their assigned queue ticket and gives a staff desk controls for calling, deferring, and completing tickets. This is project 06 in the Flutter portfolio. The default build runs a local simulation with fictional queue numbers.

## Screenshots

Light theme, English:

| Welcome | Staff desk | Patient ticket | Settings |
| --- | --- | --- | --- |
| <img src="docs/screenshots/welcome.png" alt="Welcome screen with the gradient hero banner and patient and staff demo cards" width="200"> | <img src="docs/screenshots/staff-queue.png" alt="Staff desk with status counters and ticket cards with call, defer, and complete actions" width="200"> | <img src="docs/screenshots/patient-ticket.png" alt="Patient view with a large called ticket number, status pill, and go-to-desk prompt" width="200"> | <img src="docs/screenshots/settings.png" alt="Settings with an appearance segmented control and a language list" width="200"> |

Dark theme, English:

| Welcome | Staff desk | Patient ticket | Settings |
| --- | --- | --- | --- |
| <img src="docs/screenshots/welcome-dark.png" alt="Welcome screen in the dark theme" width="200"> | <img src="docs/screenshots/staff-queue-dark.png" alt="Staff desk in the dark theme" width="200"> | <img src="docs/screenshots/patient-ticket-dark.png" alt="Patient ticket in the dark theme" width="200"> | <img src="docs/screenshots/settings-dark.png" alt="Settings in the dark theme" width="200"> |

Açık tema, Türkçe:

| Karşılama | Personel masası | Hasta görünümü | Ayarlar |
| --- | --- | --- | --- |
| <img src="docs/screenshots/welcome-tr.png" alt="Welcome screen in Turkish with the light theme" width="200"> | <img src="docs/screenshots/staff-queue-tr.png" alt="Staff desk in Turkish with the light theme" width="200"> | <img src="docs/screenshots/patient-ticket-tr.png" alt="Patient ticket in Turkish with the light theme" width="200"> | <img src="docs/screenshots/settings-tr.png" alt="Settings in Turkish with the light theme" width="200"> |

Koyu tema, Türkçe:

| Karşılama | Personel masası | Hasta görünümü | Ayarlar |
| --- | --- | --- | --- |
| <img src="docs/screenshots/welcome-tr-dark.png" alt="Welcome screen in Turkish with the dark theme" width="200"> | <img src="docs/screenshots/staff-queue-tr-dark.png" alt="Staff desk in Turkish with the dark theme" width="200"> | <img src="docs/screenshots/patient-ticket-tr-dark.png" alt="Patient ticket in Turkish with the dark theme" width="200"> | <img src="docs/screenshots/settings-tr-dark.png" alt="Settings in Turkish with the dark theme" width="200"> |

## Features

- Follow one assigned ticket in the patient view. Staff see the active queue sorted by ticket number.
- Call a waiting ticket, defer or complete a called ticket, or call a deferred ticket again.
- In Firebase mode, show when a snapshot comes from the in-memory cache and require a live transaction for updates. Cached calls omit the prompt to go to the desk.
- Switch between English and Türkçe, with Light, Dark, and System appearance.
- See queue counters for waiting, called, and deferred tickets on the staff desk, and a large color-coded ticket number in the patient view.
- Use one Material 3 interface on phones and tablets, with status shown by text and icon as well as color, and screen-reader announcements for live changes.
- Try both roles locally in Demo mode, or use Firebase Auth and Firestore through the Local Emulator Suite.

## Design and theming

The interface uses Material 3 with a calm teal and sky-blue clinic palette defined in `lib/core/theme.dart`. One `clinicTheme(Brightness)` function builds both the light and dark themes, so buttons, cards, inputs, segmented buttons, progress indicators, and snack bars share the same shapes and colors.

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| Primary | `#0F766E` | `#5EEAD4` | Primary actions, selection, focus |
| Hero gradient | `#0D9488` → `#0284C7` | `#134E4A` → `#0C4A6E` | Logo mark and page headers |
| Waiting | `#0284C7` | `#38BDF8` | Tickets waiting to be called |
| Called | `#059669` | `#34D399` | Tickets called to the desk |
| Deferred | `#D97706` | `#FBBF24` | Deferred tickets |
| Completed | `#64748B` | `#94A3B8` | Completed tickets |
| Danger | `#DC2626` | `#F87171` | Errors and failed updates |

Status colors live in the `ClinicPalette` theme extension, and `statusStyle` in `clinic_widgets.dart` maps every `TicketStatus` to one color pair and icon, so badges, counters, ticket numbers, and the patient prompt always agree. Shared building blocks such as `ClinicLogo`, `HeroBanner`, `QueueBadge`, `Notice`, `SectionLabel`, and `TicketNumber` are in `lib/features/queue/presentation/clinic_widgets.dart`. Status is never conveyed by color alone: each badge also carries an icon and a text label.

The screenshots above are rendered at 390 × 844 logical pixels from the demo repository with Roboto and Material Icons.

## Localization

The app ships with English and Turkish. Strings live in ARB files under `lib/l10n/`, with `app_en.arb` as the template, and `flutter gen-l10n` generates `AppLocalizations` (the generated Dart files are not committed). Times use the active locale through `flutter_localizations`. The language defaults to English and can be changed in Settings, which stores the choice.

To add a language, for example German:

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_de.arb`, set `"@@locale": "de"`, and translate the values. Keep the `{number}` and `{time}` placeholders.
2. Run `flutter gen-l10n`.
3. Accept the new code in `Preferences.load` and `PreferencesCubit.setLanguage` in `lib/core/preferences.dart`, add a name string such as `german` to the ARB files, and add an entry to the language list in `lib/features/queue/presentation/settings_page.dart`.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Provide responsive patient and desk views with a themed light and dark design, text status labels, and screen-reader announcements. |
| Flutter Bloc and Cubit | Model session and queue loading, write progress, and failure states explicitly. |
| Firestore and Firebase Auth | Stream ticket changes and enforce account-based access on the backend. |
| get_it and go_router | Inject either repository through the same contract and define the guide and Settings routes. |
| SharedPreferencesAsync and Flutter localization | Retain theme and language and generate typed bilingual interface text. |

## Architecture

```mermaid
flowchart TD
    UI["Patient and staff Flutter views"] --> CUBIT["Session and queue Cubits"]
    CUBIT --> CONTRACT["ClinicRepository and typed results"]
    DEMO["In-memory simulation"] -. implements .-> CONTRACT
    REAL["Firestore repository"] -. implements .-> CONTRACT
    REAL --> AUTH["Firebase Auth and staff claim"]
    REAL --> RULES["Firestore Security Rules"]
    RULES --> DB[("Tickets")]
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── backend/
│   ├── firestore.test.mjs
│   └── seed-emulator.mjs
├── docs/screenshots/
├── integration_test/clinic_flow_test.dart
├── ios/
├── lib/
│   ├── core/
│   ├── features/queue/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── clinic_app.dart
│   └── main.dart
├── test/
├── tool/check_coverage.dart
├── firebase.json
├── firestore.indexes.json
├── firestore.rules
├── package-lock.json
├── pubspec.lock
└── pubspec.yaml
```

## Firestore schema and access

The document path is `tickets/{patientUid}`, where the document ID is the assigned Firebase Auth UID. A patient account can read that single document. Desk accounts require the `queue_staff: true` custom claim from a trusted administrator. Staff can request up to 100 active tickets, ordered by number. The repository uses a composite index on `status` and `number`.

| Field | Type | Purpose |
| --- | --- | --- |
| `number` | Integer | Display ticket number. |
| `status` | String | `waiting`, `called`, `deferred`, or `completed`. |
| `revision` | Integer | Optimistic concurrency check for staff actions. |
| `updatedAt` | Timestamp | Server-controlled last status change. |

Trusted provisioning assigns ticket numbers and UIDs. Client writes can change only status, revision, and the server timestamp. Firestore checks role, transition, and revision together. Persistent Firestore caching and Android backup are disabled. The ticket schema stores no patient names, diagnoses, or notes. [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/rules-conditions) · [Firebase custom claims](https://firebase.google.com/docs/auth/admin/custom-claims)

## Run the default demo

Use Flutter **3.47.7**, Dart **3.13.5**, and an Android emulator or device. iOS builds require macOS and Xcode. Select a signing team in Xcode for physical iOS devices.

```bash
git clone https://github.com/yunusemrekayadev/clinic-queue.git
cd clinic-queue
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter run
```

To see both sides of a change, enter **Staff desk**, call **Ticket 12**, choose **Change view**, and open **Patient view**.

## Run against the Firebase emulators

Install Node.js **24** and Java **21** or later. Run the first two commands in one terminal, then seed and launch in a second terminal. The commands use project `demo-clinic-queue` and loopback-only Firebase emulator services.

```bash
npm ci
npm run emulators
```

```bash
npm run seed:emulator
flutter run --dart-define=CLINIC_BACKEND=emulator -d emulator-5554
```

| Demo Firebase role | Email | Emulator-only password |
| --- | --- | --- |
| Patient | `patient@example.test` | `demo-patient-only` |
| Staff | `staff@example.test` | `demo-staff-only` |

The Android emulator uses `10.0.2.2` to reach the host. The iOS simulator defaults to `127.0.0.1`. Set `FIREBASE_EMULATOR_HOST` to override it. The seed script creates missing fixtures and keeps existing statuses. Restart the emulator suite without persisted emulator data to return to the initial queue. [Connect the app to Firestore Emulator](https://firebase.google.com/docs/emulator-suite/connect_firestore)

### Connect a Firebase project

Enable Email/Password in Firebase Auth, provision the platform apps, and apply `firestore.rules` and `firestore.indexes.json` to your project. Supply an ignored `.env` file through `--dart-define-from-file=.env` containing `CLINIC_BACKEND=firebase`, `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_SENDER_ID`, and the platform's `FIREBASE_ANDROID_APP_ID` or `FIREBASE_IOS_APP_ID`. These Firebase identifiers are client configuration. Keep privileged service credentials in the trusted provisioning environment. Create test users and ticket documents there and assign staff claims with the Firebase Admin SDK.

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
npm run test:rules
flutter test integration_test -d emulator-5554
```

With newly started and seeded Auth and Firestore emulators, run the Firebase integration test using `flutter test integration_test -d emulator-5554 --dart-define=CLINIC_BACKEND=emulator`.

GitHub Actions checks the Dart suite, applies a **60%** coverage gate, runs Firestore authorization tests, exercises both Android modes, and builds a debug APK. Successful portfolio-branch runs record the matching preview in `main`, `dev`, or `test`. Download the demo APK from the run's **Artifacts** section. Commits follow Conventional Commits.

## Engineering skills demonstrated

Role-scoped Firestore access, a shared state machine for demo and server-backed workflows, transactional concurrency, cache-aware UX, and cross-layer integration testing with Firebase Auth and Firestore.

## Roadmap

- Add authenticated ticket provisioning for authorized desk administrators.
- Add a server-side clinic and day partition for multiple independent queues.

## License

[MIT](LICENSE)
