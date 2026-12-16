# Flutter Web Developer Portfolio

An animation-heavy, responsive portfolio built with **Flutter Web + GetX**.
All presentation widgets are `StatelessWidget` / `GetView`; every piece of UI
state lives in GetX controllers. Compatible with `flutter build web --wasm`
(no `dart:html`).

## Run / build

```bash
flutter pub get
flutter run -d chrome                # dev (debug: SLOW, see below)
flutter run -d chrome --release      # judge performance/feel with this
flutter test                         # smoke test at 390 / 900 / 1440 px
flutter build web --wasm             # production → build/web
```

> **Debug mode is not representative.** `flutter run -d chrome` uses the
> debug compiler (DDC): hundreds of unoptimised JS modules plus assertions.
> On a slow machine scrolling can lag by seconds. Always judge smoothness with
> `--release` or a `build web --wasm` build.

## Make it yours

Everything you need to edit is in **`lib/data/portfolio_data.dart`**. Search it for `TODO`:

| What | Where |
| --- | --- |
| Intro, email, GitHub, LinkedIn | `PortfolioData.profile` |
| Lost & Found Play Store URL | `lostAndFound.playStoreUrl` |
| Screen recordings | `media:` on any project, e.g. `ProjectMedia.video('assets/media/demo.mp4')` or a `https://` URL |
| GitHub projects | the `projects` list (title, status, platforms, features, notes, `githubUrl`) |

Put local recordings in `assets/media/` (already registered in `pubspec.yaml`).
Until a project has media, a stylised mock screen fills its slot.
Browsers only autoplay **muted** video, which is how the slot plays them.

## Structure

```
lib/
  main.dart                 GetMaterialApp, routes (/ and /project/:id)
  app/        theme.dart (palette + type), bindings.dart (controller registration)
  controllers/
    portfolio_controller.dart  sections & scroll, active nav, filter, selection,
                               expanded cards, showcase stage, drawer & breakpoint
    motion_controller.dart     reduced-motion toggle, ambient tickers (it is the
                               TickerProvider), scroll-reveal + hover/tilt state
    video_slot_controller.dart one VideoPlayerController per media slot
  models/     project.dart, profile.dart, section.dart
  data/       portfolio_data.dart  ← your content
  utils/      responsive.dart (breakpoints), links.dart (url_launcher)
  widgets/    reveal (scroll/mount entrances), hover (HoverBuilder, TiltCard),
              animated_filter_tabs, phone_frame, media_slot, ambient_background,
              common (buttons, badges, section header, Play badge, motion toggle)
  views/      home_view.dart, project_detail_view.dart,
              sections/ (hero, featured app, projects, about, contact), shell/ (nav bar, drawer)
```

## How the motion works without StatefulWidgets

* **Ambient loops** (floating orbs, pulsing "live" dots, gradient sweep) are driven by
  `AnimationController`s owned by `MotionController` via `GetTickerProviderStateMixin`.
* **Entrances** use `TweenAnimationBuilder` with `Interval` curves for staggering.
  `Reveal` plays when its block scrolls into view; the controller tracks which ids
  have been revealed. `EnterOnMount` plays on first build (hero, filtered cards, detail page).
* **Hover / 3D tilt**: pointer position is stored in the controller. Only the hovered
  card subscribes to it, and `TweenAnimationBuilder<Offset>` smooths the motion.
* **Filter tabs**: a sliding `AnimatedPositioned` indicator with an `easeOutBack` overshoot.
  The grid cross-fades through `AnimatedSwitcher` and its cards re-stagger in.
* **Hero transitions** carry each card's phone and title into `/project/:id`.
* **Parallax**: background layers move at different rates relative to the scroll position.
* **Reduced motion** follows the OS setting (`MediaQuery.disableAnimations`) until the visitor
  uses the toggle in the nav bar. Then decorative durations drop to zero, loops stop, tilt and
  parallax switch off, and every reveal shows at once.

## Performance rules

The page must be able to **go idle**: when nothing is animating, no frames are scheduled
(`test/app_smoke_test.dart` asserts this).

* Ambient loops (hero float, gradient sweep, live dots) tick only while the hero is on screen.
  The feature tour auto-plays only while its section is visible.
* Hover, tilt and reveal state is stored **per id** (`hoverOf`, `tiltOf`, `revealedOf`),
  so one hover rebuilds one widget.
* No per-pixel Rx updates. Parallax and the progress bar listen to the `ScrollController`
  directly and only move cached `RepaintBoundary` layers.
* Each section is its own sliver behind a `RepaintBoundary`, so off-screen sections aren't painted.
* No `BackdropFilter` (a full-screen blur on every scroll frame is very expensive on web).
* **Automatic lite mode:** if frame timings stay slower than about 30 fps, `MotionController.lowPerformance`
  switches off parallax, 3D tilt and the ambient loops. Entrances and transitions stay on.

## Brand / logo

`assets/brand/` holds the BA monogram (SVG and PNG, see its README). The site uses it for the
favicon, PWA icons, the nav-bar logo (`BaLogo` in `lib/widgets/ba_logo.dart`, which redraws on hover)
and the loading splash in `web/index.html`. The splash is pure HTML/CSS, so it shows instantly while
the Wasm bundle downloads. It draws the monogram on, then fades out on Flutter's `flutter-first-frame` event.

## Deploying

`build/web` is a static site (GitHub Pages, Firebase Hosting, Netlify, Vercel…).
The app uses Flutter's default hash URLs (`/#/project/lost-and-found`), so deep links
work on any static host without rewrite rules.
