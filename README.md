# Fit For Food

A calorie and weight tracker built with Flutter: set up a profile, get a daily calorie
target, log meals from a built-in food catalogue, and follow your calories and weight
over time. Everything is stored on the device, with no account needed.

| Today | Add food | History |
|---|---|---|
| ![Today screen](docs/screenshots/today-phone.png) | ![Add food](docs/screenshots/addfood-phone.png) | ![History](docs/screenshots/history-phone.png) |

| Dark theme | Wide layout |
|---|---|
| ![Dark theme](docs/screenshots/today-phone-dark.png) | ![History on a wide screen](docs/screenshots/history-desktop.png) |

## Play it

- **In your browser:** [trysac.github.io/Fit_For_Food_Flutter_App](https://trysac.github.io/Fit_For_Food_Flutter_App/)
- **Get the code:** fork this repository, or clone it:

  ```bash
  git clone https://github.com/Trysac/Fit_For_Food_Flutter_App.git
  ```

## Run it

Requires **Flutter 3.47.9** (Dart 3.13.7) or a later 3.x stable release.

```bash
cd fit_for_food_flutter_project
flutter pub get
flutter run -d chrome          # or an Android device / emulator, or -d windows
```

Other useful commands:

```bash
flutter test                                    # 45 unit and widget tests
flutter build web --release
flutter build apk --release
flutter run -d chrome --dart-define=DEMO=true   # sample profile and two weeks of data
```

## Features

- **Profile and target**: sex, age, height, weight, activity level and goal weight
  give a daily calorie target (Mifflin-St Jeor × activity factor, adjusted for losing
  or gaining weight, with a safety floor) and a protein / carbs / fat split.
- **Today**: a progress ring against the target, macro bars, and meals grouped as
  breakfast, lunch, dinner and snacks.
- **Add food**: search 124 foods in 10 categories (including Peruvian dishes such as
  ceviche and lomo saltado), pick a portion and a meal, and preview the calories.
- **History**: daily calories for 7 or 30 days against the target, and the weight
  trend towards the goal, with BMI.
- **Settings**: edit the profile, light / dark / system theme, and reset the profile,
  diary and weight log (the theme choice is kept).
- Works on phones (bottom navigation) and wide screens (navigation rail).

## What I learned / technically interesting

- **From a dead backend to offline-first.** The original university app depended on
  two Firebase projects and a GitHub gist that no longer exist, so it could not run.
  It now keeps the profile, diary and weight log as versioned JSON documents in
  `shared_preferences`, behind a small `KeyValueStore` interface. The same code runs
  on Android, web and Windows, and the tests use an in-memory store.
- **Layered structure.** `domain/` holds the models and the calorie calculator (pure
  Dart, unit-tested), `data/` the repositories and the food catalogue, `state/` a
  single `ChangeNotifier`, and `ui/` the screens.
- **Choosing dependencies on licence, not habit.** The charts moved from Syncfusion,
  whose community licence has revenue and registration conditions, to the
  MIT-licensed `fl_chart`, so anyone can fork the project.
- **Security clean-up.** A Firebase API key was hard-coded in the original code. It was
  removed, and there is no remote auth any more.
- **Testing the UI.** Widget tests cover onboarding validation, adding and removing
  food, the history stats, logging weight, editing the profile and resetting data. A
  demo build seeds sample data for screenshots without changing normal builds.

## Project layout

```text
fit_for_food_flutter_project/
  lib/domain/   models and the calorie calculator
  lib/data/     storage, repositories and the food catalogue
  lib/state/    app state (provider)
  lib/ui/       screens and widgets
  assets/data/foods.json   the food catalogue
docs/database/  the original SQL and NoSQL designs
docs/design/    the original module diagrams
```

## Credits

Originally built as a university team project by **Trysac**, **VanderleiPerez**,
**KVeramendi**, **Milagros Rivera** and **blueboya**. The 2026 rework (offline data,
redesign, tests) was done by Trysac.

- Food values in `assets/data/foods.json` are approximate, compiled for this project,
  and not a medical or dietary reference.
- Icons are Material Icons (Apache 2.0, bundled with Flutter). The app icon is
  original.
- Charts: [fl_chart](https://pub.dev/packages/fl_chart) (MIT).

## License

[MIT](LICENSE)
