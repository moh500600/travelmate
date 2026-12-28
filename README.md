# TravelMate · رفيق السفر

An Arabic-first travel companion app built with Flutter. One place for the whole trip: the next trip, the to-dos before you fly, bookings, documents and their expiry dates, the budget, the daily schedule, and an assistant that turns a sentence into a day-by-day plan.

**Built and tested:** Android (release APK) and Web.
**Not built yet:** iOS. The code targets it, but nothing has been compiled or run for iOS (it needs macOS and Xcode).

Interface is fully Arabic RTL with Arabic-Indic numerals, day and night themes, and bundled Arabic fonts. All data is stored on the device and the app works offline.

## Screenshots

| | | |
|---|---|---|
| ![Home](screenshots/home.png) | ![Tasks](screenshots/tasks.png) | ![Trip](screenshots/trip.png) |
| ![Budget](screenshots/budget.png) | ![Documents](screenshots/docs.png) | ![Assistant](screenshots/assistant.png) |

## Features

- **Trip at a glance** — destination photo, day counter, progress ring.
- **Tasks** — priorities, due dates, lists, add, complete, edit and delete.
- **Bookings and documents** — every ticket, booking and document with its number and dates, stored on the device.
- **Real budget** — spent vs planned, split by category, compared across trips.
- **Daily schedule and calendar** — the day's activities with a drawn map, and the whole trip month.
- **In-app assistant** — ask for a plan and it answers from your trip data. In this version the replies are written in advance for the kind of question you ask; it is not a connected language model.
- **Offline first** — all state is local, saved automatically after every change.

> Status of the controls: adding and saving trips, tasks, bookings, documents, expenses and activities works. Some buttons are placeholders in this build and do nothing yet: fingerprint lock, notifications, file and photo attachments, PDF export, backup and restore, share and copy trip, and the reminder toggles. Sign-in stores a name and email locally; there is no account or password check.
- **Day and night** — the same design system in both themes.

## Screens

39 distinct screens across 14 sections: splash, sign in, sign up, profile, settings, backup and sync, home, empty state, trips, archive, new trip (3 steps), trip overview, trip tabs, manage trip, tasks, new task, task detail, lists and categories, attachments and repeat, bookings, new booking, booking detail, documents, document detail, add document, budget, add expense, reports, daily schedule, add activity, calendar, assistant, proposed plan, conversations, notifications, compare trips.

## Project structure

```
lib/
├── main.dart              entry point, routing, state wiring
├── theme.dart             colours (light/night), fonts, ThemeData
├── store.dart             models + AppState + local persistence (SharedPreferences)
├── ui.dart                shared widgets (header, cards, buttons, rows)
└── screens/
    ├── auth.dart          onboarding, sign in, sign up
    ├── shell.dart         bottom navigation and its four tabs
    ├── dashboard.dart     home
    ├── trips.dart         trips, new trip (3 steps)
    ├── trip_detail.dart   overview, tasks, bookings, documents
    ├── tasks.dart         tasks, new task, task detail
    ├── bookings.dart      bookings, new booking
    ├── documents.dart     documents, detail, add document
    ├── budget.dart        budget, add expense
    ├── schedule.dart      daily schedule, add activity
    ├── assistant.dart     assistant, conversations
    ├── more.dart          profile, reports, backup and sync
    ├── notifications.dart notifications
    └── extra.dart         archive, manage trip, lists, attachments, booking detail, calendar, plan, compare, settings
```

- **State**: one `AppState` extending `ChangeNotifier`, read through `Scope` (an `InheritedNotifier`), with `TM` for the palette.
- **Persistence**: every change writes one JSON document to `SharedPreferences` under `travelmate.v1`.
- **Fonts**: Cairo and Tajawal are bundled, so the app never waits on the network for type.
- **Images**: destination photos are bundled in `assets/img`.

## Run

```bash
flutter pub get
flutter run                 # device or emulator
flutter run -d chrome       # web
```

## Build

```bash
flutter build apk --release        # Android APK
flutter build apk --release --split-per-abi   # smaller per-ABI APKs
flutter build appbundle            # Google Play
flutter build web --release        # web
# iOS is not built yet — it needs macOS and Xcode:
flutter build ipa
```

Release signing: create `android/key.properties` with `storePassword`, `keyPassword`, `keyAlias` and `storeFile`, and point it at your own keystore. Nothing secret is committed here.

## License

MIT — see [LICENSE](LICENSE). Take it, fork it, build on it.
