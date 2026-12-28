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
  <img src="docs/screenshots/home.png" width="200" alt="Home page with calories burned and eaten">
  <img src="docs/screenshots/workout.png" width="200" alt="Workout with scores and the sets from last time">
  <img src="docs/screenshots/library.png" width="200" alt="Exercise library">
  <img src="docs/screenshots/stats.png" width="200" alt="Body analysis">
</p>

## Features

**Workouts**
- Log sets one by one with reps, weight and time. What you did last time is already filled in and stays visible until the workout is finished.
- A rest timer after every set, with its own length for each exercise.
- Warm-up sets, drop sets, sets to failure and supersets. Body-weight and timed exercises only show the fields they need.
- The plates for each side of the bar, and warm-up sets on the way to the weight.
- Notes for workouts and exercises.
- Weight and reps suggested for the next workout, for every exercise with a target.
- A training plan by weekday or in turns, shown on the home page as the plan of the day.
- A score for every exercise, workout and cardio activity, compared with the last time you did it.
- Start from a built-in template, its easier version for a starting or deload week, or your own, change the order, and swap exercises for alternatives.
- Repeat an earlier workout with one tap, or save it as a template.
- A calendar that highlights the days you trained.
- Templates you can share as text, and finished workouts as a picture or text.

**Exercise library**
- More than 100 exercises, searchable by name or muscle and filtered by equipment and favorites, with instructions and links to videos.
- Everything you did with an exercise, with a chart, an estimated one-rep max and your records.
- Add your own exercises.

**Weight, calories and body**
- Charts for calories eaten and for the trend of your weight, each with a goal.
- Foods with calories and protein, typed in, picked from more than 150 built-in ones or found by their barcode.
- Calories burned so far today, with a goal for the day or the week. There are more than 30 activities. Workouts count by themselves, and weight lifting and cardio are estimated and shown apart.
- Steps, activities and the weight from your scale, read from Samsung Health, Garmin, Fitbit and other apps, if you allow it.
- BMI, body composition and expected progress, with growth charts for ages 5 to 17, and how much you need to eat with your daily life and weekly training. These are estimates, not medical advice, and every body detail is optional.
- What you really need to eat, worked out from what you ate and how your weight changed.
- Your sets per muscle group for each week, and how much of the planned training you did.
- A history of body measurements and photos.
- Suggestions for what to eat, without the foods you leave out and with amounts that fit the calories left today. What you burn is added to them.
- Ways to burn what you ate above your goal, with the time each one takes at your weight.
- A home page with its cards in your own order. Goals, units and reminders can be changed right where they are shown.
- Reminders to weigh yourself, to eat at recommended or your own times, to burn calories, and to train on planned days.

**Everywhere**
- Kilograms and centimeters, or pounds and inches.
- Light and dark theme, and layouts that fit small screens and large text.
- Dates and decimals in the format of your region.
- One file to back up all your data and restore it on any device, saved every week in a folder of your choice on Android, Windows and Linux. Tables of your workouts and weights for other programs.
- Undo for workouts, exercises, activities and weekly training you deleted by mistake.
- A few short pages that help you set up the app, and solid cards for more contrast.
- No account. Your data is stored on your device, and only leaves it when you share or export something. When you scan a barcode, only its number goes to [Open Food Facts](https://world.openfoodfacts.org), after you agreed. The backups that Android and iOS make of the phone can include your data.

## Where the numbers come from

| Estimate | Based on |
|---|---|
| Calories at rest | Mifflin-St Jeor, or Katch-McArdle when body fat is known |
| Daily life without training | 1.45 to 2.2 times the calories at rest, as [measured](https://archive.unu.edu/unupress/food2/UID01E/UID01E08.HTM) for people who live like that. With steps from other apps, your usual day in the last 4 weeks decides instead: from 1.45 for up to 5,000 steps to 1.85 for 10,000 or more |
| Activities | Weight × hours × (MET − 1), with the values of the [2024 Adult Compendium](https://pacompendium.com). An hour of lifting is 3.5 MET, an hour of running at 8 km/h is 8.5 |
| Workouts | The time you enter, or else what the app measured while you logged the sets or what a watch recorded. Without any of them, 3 minutes per set including rest |
| Steps | [100 steps a minute](https://pubmed.ncbi.nlm.nih.gov/29858465/) are 3 MET. All of them are shown as burned, but only those above a usual day (5,000 to 12,500, depending on your daily life) add to what you can eat |
| Ages 5 to 17 | CDC growth charts, the Dietary Reference Intakes for Energy (2023) and the Schofield equations |

An activity only counts what it burns on top of resting, because the rest is already part of daily life. That's why the numbers are lower than those of a watch, which often include it.

## Steps and activities from other apps

JimBro can read what your phone, watch and other apps recorded. Turn it on in the settings, under "Other apps".

| Platform | Where it comes from |
|---|---|
| Android 14 and newer | Health Connect, which is part of Android |
| Android 9 to 13 | Health Connect, which you can install from Google Play |
| iOS | Apple Health |
| Windows, Linux, web | Nothing to read there, so log activities by hand |

Each app has to share its data first. In Samsung Health, that's under Settings > Health Connect. New data is read whenever you open JimBro, going back up to 30 days the first time.

Nothing is counted twice. Walks are part of the steps of that day, a workout you logged takes the time and calories of your watch, and what you log by hand replaces the same activity from another app. What JimBro reads stays on your device.

The other switches under "Other apps" are for a smart scale, whose first weight of a day is used unless you type one in, and for sharing your workouts and weights with the other apps. JimBro doesn't read back what it shared, and shares no workout your watch already recorded.

## Reminders on each platform

| Platform | When reminders arrive |
|---|---|
| Android, iOS | Also while the app is closed. Android 14 and newer can be up to an hour late until you allow exact times in the settings |
| Windows | Also while the app is closed, for 30 days after you last opened it |
| Linux, web | Only while the app is open |

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44 or newer, and the tools for the platform you build for:

| Platform | Tools |
|---|---|
| Android | Android SDK and JDK 24 or newer |
| iOS | A Mac with Xcode. The app needs iOS 15 or newer |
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

### Installing on Android

With the phone connected over USB and USB debugging on, this installs or updates the app and keeps its data:

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Don't use `flutter install` for that, because it removes the old app first, with everything in it.

You can also copy the APK to the phone and open it there. Google Play Protect may then recommend a scan, because it doesn't know the app yet. It asks less about apps that many people have installed with the same signing key, so keep one key for all versions.

Android only installs an update that is signed with the same key as the app on the phone. By default, that's the debug key of the computer that builds it. To use another one, create `android/key.properties`, which git ignores:

```properties
storeFile=C:/path/to/key.jks
storePassword=...
keyAlias=...
keyPassword=...
```

## Updating

When you open the app, it looks for a newer [release](https://github.com/megameganime/JimBro/releases) once a day and asks whether you want to update. "Check for updates" in the settings does that right away. Only the version is looked up, and nothing about you is sent.

| Platform | What happens |
|---|---|
| Android | The app downloads the APK and opens Android's installer. The first time, Android asks you to allow installs from JimBro |
| Windows, Linux (x64) | The app downloads the new version, replaces its own files and starts again |
| Web | The page loads again with the newest files |
| iOS | "Check for updates" opens the website, because an app can't install its own update there. The app doesn't ask by itself |

Your data stays where it is.

### Publishing a version

1. Raise both parts of `version` in `pubspec.yaml`, for example from `1.1.0+2` to `1.2.0+3`, and the version in `lib/version.dart`. Android refuses a lower number after the `+`.
2. Describe the version in `CHANGELOG.md`, under the headings listed there. `bash tool/release_notes.sh 1.2.0` shows the text of the release page.
3. Push the commit, then its tag: `git tag v1.2.0 && git push origin v1.2.0`.

GitHub then tests and builds the app and publishes the files. For that, the repository needs four secrets: `SIGNING_KEY`, which is the key file as Base64, `ALIAS`, `KEY_STORE_PASSWORD` and `KEY_PASSWORD`.

## Tests

```sh
flutter analyze
flutter test
```

The tests in `integration_test/` run the real app with a real database. They use a separate database, and a separate app on Android, so your own data is safe. On an iPhone, add `--no-uninstall`, or they remove the app with its data afterwards:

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
| `lib/logic` | Scores, body and activity estimates, the calorie plan and what reminders say |
| `lib/models` | Workouts, units, body details |
| `lib/data` | Built-in exercises, templates, dishes and activities |
| `lib/local_storage` | The database |
| `lib/services` | Notifications, reminders, updates, and what other apps recorded |
| `tool` | Creates the app icons and the pictures above |

After changing the tables in `lib/local_storage/database.dart`, raise `schemaVersion`, add the upgrade step and run:

```sh
dart run build_runner build
```

The logo is drawn in `lib/widgets/logo.dart`. To create the icons of all platforms from it again, or the pictures above:

```sh
flutter test tool/generate_icons.dart
flutter test tool/readme_pictures.dart
```
