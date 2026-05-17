# Mood Tracker

A small Flutter web take-home I built: one screen, tap a face to log how you feel, and the last seven entries scroll across a horizontal timeline. The five mood faces are hand-painted with `CustomPainter` from canvas primitives — no images, no icon fonts, no emoji. Tapping any past entry replays its face animation.

> **Live demo:** https://mood-tracker-sigma-pied.vercel.app

## Running it

```bash
flutter pub get
flutter run -d chrome
```

Tests:

```bash
flutter test
```

Production build:

```bash
flutter build web --release
```

## How I'd deploy

If you don't already have a Firebase project, Vercel is the path of least resistance:

```bash
flutter build web --release
cd build/web
npx vercel --prod
```

For Firebase Hosting:

```bash
flutter build web --release
firebase init hosting   # public dir: build/web, single-page app: yes
firebase deploy --only hosting
```

## How it's put together

The project is laid out by layer — `domain/`, `data/`, `presentation/` — with dependencies pointing only inward. The `domain/` types are pure Dart with no Flutter imports, so they could move into a shared package as-is.

```
lib/
├── main.dart                      # ProviderScope wraps the app
├── app.dart, theme.dart           # MaterialApp + Material 3 theme
├── domain/
│   ├── mood.dart                  # enum Mood with per-face geometry + accent
│   └── mood_entry.dart            # immutable value type + JSON
├── data/
│   ├── prefs_provider.dart        # SharedPreferencesAsync as a Provider
│   └── mood_repository.dart       # load/save List<MoodEntry> as JSON
└── presentation/
    ├── controllers/mood_controller.dart   # AsyncNotifier<List<MoodEntry>>
    ├── painting/mood_face_painter.dart    # CustomPainter, animation via repaint
    ├── widgets/                            # ambient bg, greeting, face, picker, timeline
    └── screens/home_screen.dart
```

I went back and forth on Riverpod 3 with vs. without code generation. The docs themselves recommend skipping `riverpod_generator` unless you're already using codegen for something else, and I didn't want the `build_runner` overhead for a project this small. The manual `AsyncNotifierProvider<T, S>(T.new)` syntax reads fine, and the controller is short enough that the wiring isn't noise.

Persistence goes through a `MoodRepository` that wraps the newer `SharedPreferencesAsync` API (the legacy `getInstance()` is on its way out). Keeping the repo as its own provider means the controller test overrides `moodRepositoryProvider` with a tiny in-memory fake instead of touching prefs at all.

The painter is a pure function of the `Mood` enum. Each mood carries its `mouthCurvature`, `eyebrowTilt`, `eyeScale`, and `eyeOffsetY`; the paint code reads those and draws — no per-mood branching. When a face is animating (after a log tap or a timeline replay), the painter gets the `Animation<double>` through its `repaint:` constructor, so the animation ticks bypass widget rebuilds and go straight to the canvas.

If I had more time I'd wire up `riverpod_lint` (the resolver fights me on it at Flutter 3.41 because of an analyzer pin), add a small calendar heatmap, and let each entry carry an optional one-line note.
