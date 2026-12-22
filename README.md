# Janakiraman V — Developer Portfolio

My portfolio site, built with **Flutter Web** and hosted on **Firebase Hosting**.

**Live site:** https://janakiraman-portfolio.web.app

## What's on it

- **Hero:** three of my apps on phones that rise into a fan and lean to the pointer
- **Statement:** one full-screen sentence that lights up word by word on scroll
- **Four apps:** a pinned phone running small working versions of a helpdesk, a call
  tracker, a drone booking app and Mynt, on sample data. Scrolling changes the app
- **Inside Mynt:** what I do on my full-time product
- **Performance case study:** all 1,378 stuttered frames drawn as dots. Scrolling
  counts them down to the 59 left after the fixes, followed by before/after bars
- **Other projects**, **Services** with an enquiry form,
  **Experience** as a sideways journey, and **Contact**

Adding `?project` to the URL opens the enquiry form directly.

## Design

One blue on white, near-black and pale tints of itself. Coral appears only where
something is wrong (the stuttered frames), and green and red only on prices. One
typeface, [Anek Latin](https://github.com/EkType/Anek) by Ek Type (SIL OFL), is
bundled as a variable font.

`web/index.html` draws the opening (headline, buttons, panel) in plain HTML while
Flutter downloads, with a 33 KB subset of the font, so visitors read it at once and
nothing moves when Flutter takes over. It copies `hero_section.dart` and
`top_bar.dart`: change them together. `first_paint_test.dart` checks the words match.

Scenes are driven by scroll position at paint time (`scroll_scenes.dart`), so they
stay in step with the wheel and run backwards too. With reduced motion, or on very
short screens, every scene becomes a normal static section.

The page follows reduced-motion settings and stops the price feed once nothing on
screen uses it. Screen reader support starts on the first Tab press or through
Flutter's "Enable accessibility" button, because keeping that hidden copy of the page
in step was the largest cost of scrolling on weak processors.

Each scene repaints only when its own picture changes, the hero phones are drawn once
and moved as pictures, and a mouse wheel glides instead of jumping
(`glide_scroll.dart`).

## Project structure

```text
lib/
├── main.dart
├── home_screen.dart             # page order, top bar, section scrolling
├── first_frame*.dart           # hands over from index.html once Flutter is on screen
├── reduced_motion*.dart        # asks the browser, which Flutter Web doesn't
├── theme.dart                   # colour and type tokens
├── market_feed.dart             # simulated prices for the Mynt screen, batched
├── data/portfolio_data.dart     # all copy, figures and links
└── widgets/
    ├── common.dart              # sections, buttons, links, choices
    ├── glide_scroll.dart        # smooth mouse wheel scrolling
    ├── scroll_scenes.dart       # pinned scenes, receding and stacked cards, word reveals
    ├── top_bar.dart
    ├── hero_section.dart
    ├── statement_section.dart
    ├── mynt_section.dart
    ├── app_phone.dart           # the phone and its four apps
    ├── apps_section.dart        # the pinned phone scene
    ├── stutter_section.dart     # performance case study and dot field
    ├── other_work_section.dart
    ├── profile_sections.dart    # services, experience, contact
    ├── offer_art.dart           # drawings on the service cards
    └── project_form.dart
test/
├── layout_test.dart             # whole page at ten screen sizes; fails on overflow
├── demo_test.dart               # the four phone apps and what you can do in them
├── first_paint_test.dart        # the opening in index.html matches the app's copy
└── form_test.dart               # enquiry form validation
```

All content lives in `lib/data/portfolio_data.dart`, so updating the site means
editing data, not widgets.

## Run locally

```bash
flutter pub get
flutter run -d chrome
flutter test
```

## Deploy

Built with WebAssembly. Chrome, Edge and other Chromium browsers load the Wasm
build; Flutter gives Safari and Firefox the JavaScript build. `firebase.json` sets
COOP/COEP headers so the Wasm renderer can run multi-threaded.

There is no service worker: Flutter's downloads both builds before the first
frame. `web/index.html` removes the one earlier versions installed, and preloads
the Wasm files.

```bash
flutter build web --wasm --release --pwa-strategy=none
firebase deploy --only hosting
```
