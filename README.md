# Arun Suman — Flutter Developer Portfolio

A single-page portfolio website built with **Flutter Web** and **Dart**.

## Run it

```bash
flutter pub get
flutter run -d chrome          # development
flutter build web --release    # production bundle in build/web/
flutter test                   # 34 tests
```

Serve the release build from any static host:

```bash
cd build/web && python3 -m http.server 8000
```

## Project structure

```
lib/
├── main.dart                       # entry point
├── app.dart                        # MaterialApp, theme wiring, text-scale clamp
├── core/
│   ├── constants/app_colors.dart   # Flutter-inspired palette + gradients
│   ├── theme/
│   │   ├── app_theme.dart          # light & dark ThemeData, type scale
│   │   └── theme_controller.dart   # ThemeMode notifier + InheritedNotifier
│   ├── services/
│   │   ├── resume_service.dart     # loads the bundled PDF
│   │   ├── resume_download_web.dart# blob + anchor download (web)
│   │   └── resume_download_stub.dart
│   └── utils/
│       ├── responsive.dart         # breakpoints, gutters, grid columns
│       ├── section_navigator.dart  # scroll controller, anchors, active section
│       └── launcher.dart           # url_launcher wrapper (mailto/tel/https)
├── data/
│   ├── models.dart                 # Skill, Project, ExperienceItem, …
│   └── portfolio_data.dart         # ALL site content lives here
├── widgets/                        # reusable UI
│   ├── animated/                   # viewport trigger, reveal, counter, hover
│   ├── background/aurora_background.dart
│   ├── glass_card.dart  buttons.dart  tag_chip.dart
│   ├── bento_grid.dart             # packing layout behind the skills grid
│   ├── project_gallery.dart        # paged screenshot viewer
│   ├── device_mockup.dart          # generated mockup for projects with no shots
│   ├── live_phone/                 # interactive Flutter app in a phone (hero)
│   └── section_shell.dart          # section wrapper, header, responsive grid
├── navigation/                     # top nav bar + mobile drawer
├── sections/                       # hero, about, skills, experience, projects,
│                                   # services, how-i-work, why-hire-me, education,
│                                   # contact, footer
└── screens/home_screen.dart        # assembles the page
```

**All copy and links live in `lib/data/portfolio_data.dart`** — no strings are
hard-coded in widgets, so content can be updated without touching layout code.

## Editing content

| What | Where |
| --- | --- |
| Name, role, contact details | `PortfolioData` identity block |
| Play Store links | `PortfolioData.playStoreUrls` |
| Projects, skills, services | the corresponding lists in `portfolio_data.dart` |
| Résumé PDF | replace `assets/resume/Arun_Suman_Flutter_Developer_CV.pdf` (keep the filename) |
| Project screenshots | `screenshots:` on each `Project`; files in `assets/images/` |
| Project links (store, site, plugin) | `links:` on each `Project` |
| Page title, meta tags, JSON-LD | `web/index.html` |

### Still to fill in

- **`PortfolioData.githubUrl`** is empty. The GitHub button in the contact
  section and footer stays hidden until it is set — nothing renders a dead
  link. Set it and the buttons appear automatically.
- `web/index.html`, `web/robots.txt` and `web/sitemap.xml` use
  `https://arunsuman.dev/` as the canonical URL. Replace it with the real
  domain before deploying.


## Deploying to Vercel

The repo is ready to deploy as-is — `vercel.json` tells Vercel how to build a
Flutter project, which it does not know natively.

1. Push this repo to GitHub.
2. On [vercel.com](https://vercel.com) → **Add New… → Project** → import the repo.
3. Leave every field on its default and press **Deploy**. `vercel.json` already
   sets the framework (none), the build command and the output directory.

**What the build does.** Vercel's build image has no Flutter SDK, so the build
command clones it (shallow, pinned release tag) and then runs
`flutter build web --release`, publishing `build/web`. The first deploy takes a
few minutes because of the SDK clone; later ones are faster.

The SDK is pinned to the release the site is developed and tested with
(`-b 3.41.7` in `vercel.json`'s `buildCommand`). Tracking `stable` instead
let a newer SDK ship an icon font missing some of the site's icons, so bump
the tag deliberately, after testing locally on the same version.

`build/` is git-ignored — Vercel builds from source rather than serving a
committed bundle, so the deployed site can never drift from the code.

### Live site

**https://flutter-portfolio-virid-zeta.vercel.app/**

The canonical URL, `og:url`, `robots.txt` sitemap line, `sitemap.xml` and the
JSON-LD `url` all point at it. If the site later moves to a custom domain,
update those five places together — a canonical pointing at the old host would
keep the new one out of search results.

## Notes on behaviour

- **Contact form** validates name, email, subject and message, then opens the
  visitor's mail client with the message pre-filled. The site is a static
  build with no server, so nothing is silently dropped — the visitor always
  ends up with a message they can see and send.
- **Résumé download** reads the bundled PDF through `rootBundle` and hands it
  to the browser as a blob download, so the asset is never duplicated.
- **Project galleries** page manually — arrows, dots and a counter. Only the
  visible screenshot of each project is decoded, so the section's ~29 images
  do not all load up front.
- **Animations** are one-shot and scroll-triggered. The only continuous
  animation is the ambient background, painted by a single `CustomPaint` on
  a 30-second loop inside a `RepaintBoundary`.
- **Dependencies**: `url_launcher` and `web` only.

## Tests

```
test/widget_test.dart      rendering, nav, theme toggle, form validation, content integrity
test/responsive_test.dart  every section at 9 breakpoints (360px–1920px), overflow-free
test/counter_test.dart     stat counters count up when scrolled into view
test/live_phone_test.dart  phone demo: tour, tabs, app detail + back, chat
test/assets_test.dart      the resume PDF is really bundled
                           (screenshot assets are covered in widget_test.dart)
```
