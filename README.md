<p align="center"><img src="assets/logo.png" width="96" alt=""></p>
<h1 align="center">JimBro</h1>

<p align="center">
  A gym companion that logs your workouts, weight and calories, and shows whether you are getting stronger.<br>
  One app for Android, iOS, Windows, Linux and the web.
</p>

<p align="center">
  <a href="https://github.com/megameganime/JimBro/actions/workflows/ci.yml"><img src="https://github.com/megameganime/JimBro/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home page with calories and weight">
  <img src="docs/screenshots/workout.png" width="200" alt="Workout with scores and the sets from last time">
  <img src="docs/screenshots/library.png" width="200" alt="Exercise library">
  <img src="docs/screenshots/stats.png" width="200" alt="Body analysis">
</p>

## Features

**Workouts**
- Log sets with reps, weight and time. What you did last time stays visible until the workout is finished.
- A score for every exercise and workout, compared with the last time you did it.
- Start from a built-in template or your own, change the order, and swap exercises for alternatives.
- A calendar that highlights the days you trained.

**Exercise library**
- More than 100 exercises, searchable by name or muscle, with instructions and links to videos.
- Add your own exercises.

**Weight, calories and body**
- Charts for weight and calories, each with a goal.
- BMI, body composition, calorie needs and expected progress, with growth charts for ages 5 to 17. These are estimates, not medical advice, and every body detail is optional.
- Suggestions for what to eat, with amounts that fit the calories left today.
- Ways to burn what you ate above your goal, with the time each one takes at your weight.
- Reminders to weigh yourself, to eat at recommended or your own times, and to burn calories.

**Everywhere**
- Kilograms and centimeters, or pounds and inches.
- Light and dark theme, and layouts that fit small screens and large text.
- No account. Your data is stored in a database on your device and never uploaded.

## Reminders on each platform

| Platform | When reminders arrive |
|---|---|
| Android, iOS | Also while the app is closed |
| Windows | Also while the app is closed, for 30 days after you last opened it |
| Linux, web | Only while the app is open |

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44 or newer, and the tools for the platform you build for:

| Platform | Tools |
|---|---|
| Android | Android SDK and JDK 24 or newer |
| iOS | A Mac with Xcode |
| Windows | Visual Studio with the "Desktop development with C++" workload, including ATL |
| Linux | `clang cmake ninja-build pkg-config libgtk-3-dev` |
| Web | Chrome |

```sh
git clone https://github.com/megameganime/JimBro.git
cd JimBro
flutter pub get
flutter run
```

To build a release version for one platform:

```sh
flutter build apk       # or: ipa, windows, linux, web
```

## Tests

```sh
flutter analyze
flutter test
```

The tests in `integration_test/` run the real app with a real database. They use a separate database, so your own data is safe:

```sh
flutter test integration_test -d windows    # or: linux, or the id of a phone or emulator
```

In a browser they need [ChromeDriver](https://googlechromelabs.github.io/chrome-for-testing/) running on port 4444:

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d web-server --browser-name=chrome
```

All of this runs on GitHub for every push and pull request.

To look at every page and dialog on five screen sizes, save pictures of them to `build/screenshots/`:

```sh
flutter test --dart-define=SCREENSHOTS=true test/small_screens
```

## Project structure

| Folder | Contents |
|---|---|
| `lib/pages`, `lib/widgets` | Pages and the parts they share |
| `lib/logic` | Scores, body estimates, the calorie plan and what reminders say |
| `lib/models` | Workouts, units, body details |
| `lib/data` | Built-in exercises, templates, dishes and activities |
| `lib/local_storage` | The database |
| `lib/services` | Notifications and the reminders |
| `tool` | Creates the app icons |

After changing the tables in `lib/local_storage/database.dart`, raise `schemaVersion`, add the upgrade step and run:

```sh
dart run build_runner build
```

The logo is drawn in `lib/widgets/logo.dart`. To create the icons of all platforms from it again:

```sh
flutter test tool/generate_icons.dart
```
