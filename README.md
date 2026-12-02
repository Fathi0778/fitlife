# FitLife – Smart Health & Fitness Tracker

A Flutter mobile app for tracking daily health and fitness: activity,
workouts, water, sleep and BMI, with personal goals, progress charts,
rule-based smart insights and full offline support.

Developed for **CI6330 Mobile Application Development – Coursework 2**
(Health & Fitness), Kingston University.

| Part | Repository |
|------|------------|
| Mobile app (this repository) | https://github.com/Fathi0778/fitlife |
| Backend service (Node.js/Express REST API) | https://github.com/Fathi0778/fitlife-api |
| Hosted backend | https://fitlife-api-0flf.onrender.com/api/health |

---

## Features

**Account**
- Register, log in, log out and reset password (Firebase Authentication)
- Edit profile name, delete account and all data (with password confirmation)
- Light, dark and system theme

**Health tracking (create, read, update, delete)**
- **Activity:** daily steps and everyday calories (one record per day)
- **Workouts:** type, duration, intensity, calories and notes
- **Water:** quick-add buttons and custom amounts, daily progress
- **Sleep:** bedtime and wake-up time with overnight handling and quality
- **BMI:** calculated from height and weight, with category and trend chart

**Goals, progress and insights**
- Personal daily goals (steps, calories, water, sleep) and a weekly workout goal
- Dashboard with a daily health score and goal progress
- History with type and date filters, edit, delete and undo
- Progress charts for the last 7 or 30 days
- Smart insights: today's tips, weekly workout goal, 7-day trends and streaks
- Weekly report calculated by the FitLife API backend

**Offline first**
- Records can be added, edited and deleted without internet
- Changes are saved on the device and synced automatically when back online
- Sync status banner and a cloud icon on records waiting to sync

---

## Architecture

The app uses **MVVM with the Repository pattern** and **Provider** for state.

```
View (screens & widgets)
   │  watches
ViewModel (ChangeNotifier: state, validation, user actions)
   │  calls
Repository (app-level data operations, friendly errors)
   │  calls
Service (Firebase Auth, Cloud Firestore, FitLife API, connectivity, preferences)
```

```
┌──────────────────────┐  Firebase SDK (offline cache)  ┌──────────────────────┐
│   FitLife app        │ ─────────────────────────────▶ │  Cloud Firestore     │
│   (Flutter)          │                                │  users/{uid}/...     │
│                      │  HTTPS + Firebase ID token     ├──────────────────────┤
│   Weekly report ─────┼─────────────▶ fitlife-api ────▶│  (same data)         │
└──────────────────────┘                                └──────────────────────┘
```

- Trackers, history, progress and insights read and write Firestore directly,
  so they work offline.
- The weekly report is calculated by the separate **fitlife-api** service. The
  app sends the user's Firebase ID token and the server only returns that
  user's data.

### Firestore data

```
users/{uid}                       profile (name, email, timestamps)
users/{uid}/goals/daily_goals     personal goals
users/{uid}/activities/{date}     one activity record per day
users/{uid}/workouts/{id}
users/{uid}/water_records/{id}
users/{uid}/sleep_records/{date}  one per night (wake-up date)
users/{uid}/bmi_records/{id}
```

Security rules only allow a logged-in user to read and write their own
`users/{uid}` documents.

---

## Project structure

```
lib
├── core
│   ├── constants      colours, record styles, API settings
│   ├── insights       rule-based insight engine (pure Dart)
│   ├── theme          light and dark Material 3 themes
│   ├── utils          dates, formatters, filters, error mapping
│   └── validators     form and sleep validation
├── models             data classes (activity, workout, water, sleep, BMI, goals, report…)
├── repositories       auth, goals, health records, reports
├── services           Firebase Auth, Firestore, FitLife API, connectivity, sync, preferences
├── viewmodels         one ViewModel per screen
├── views              screens grouped by feature
├── widgets            reusable components and custom-painted charts
├── routes             named routes
└── main.dart
test                   unit and widget tests
```

---

## Technology

| Purpose | Package |
|---------|---------|
| UI | Flutter, Material 3 |
| State management | provider |
| Authentication | firebase_auth |
| Database (with offline persistence) | cloud_firestore |
| Charts | fl_chart (plus custom painters) |
| Connectivity | connectivity_plus |
| Local settings | shared_preferences |
| Dates and numbers | intl |

---

## Running the app

Requirements: Flutter SDK, Android Studio (Android SDK and an emulator) and
the Firebase project configuration (`lib/firebase_options.dart`).

```bash
flutter pub get
flutter run
```

The weekly report uses the hosted API by default. To use the API running on
the same computer as the Android emulator instead:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

The free hosting plan puts the server to sleep when it is not used; the first
report after that can take up to a minute, and the app shows a
"Waking up the server" message while it waits.

---

## Testing

```bash
flutter analyze
flutter test
```

Unit and widget tests cover validators, models, BMI calculation, date filters,
formatters, history filtering, progress data, the insight engine, the weekly
report model and reusable components. Manual testing covered every screen,
offline use and automatic sync, and error messages.

---

## Security and privacy

- Passwords are handled only by Firebase Authentication and are never stored
  in Firestore or on the device.
- Firestore rules restrict every user to their own data.
- The backend verifies the Firebase ID token on every data request.
- Release signing keys are not committed to the repository.
- Health information in the app is for personal tracking only and is not
  medical advice.
