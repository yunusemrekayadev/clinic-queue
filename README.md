# Clinic Queue

[![Flutter CI](https://github.com/yunusemrekayadev/clinic-queue/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/clinic-queue/actions/workflows/ci.yml)

Clinic Queue lets a patient follow their assigned queue ticket and gives a staff desk controls for calling, deferring, and completing tickets. This is project 06 in the Flutter portfolio. The default build runs a local simulation with fictional queue numbers.

## Screenshots

| Patient ticket | Staff desk |
| --- | --- |
| <img src="docs/screenshots/patient-ticket.png" alt="Patient view with a called ticket and its status" width="300"> | <img src="docs/screenshots/staff-queue.png" alt="Staff desk with waiting, called, and deferred demo tickets" width="300"> |

## Features

- Follow one assigned ticket in the patient view. Staff see the active queue sorted by ticket number.
- Call a waiting ticket, defer or complete a called ticket, or call a deferred ticket again.
- In Firebase mode, show when a snapshot comes from the in-memory cache and require a live transaction for updates. Cached calls omit the prompt to go to the desk.
- Switch between English and Türkçe, with Light, Dark, and System appearance.
- Try both roles locally in Demo mode, or use Firebase Auth and Firestore through the Local Emulator Suite.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Provide responsive patient and desk views with text status labels and screen-reader announcements. |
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
