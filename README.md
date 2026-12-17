# The Journey of a Champion — Flutter app

A mobile port of the Omar Artan documentary HTML page. It has the same 8 chapters, 10-second auto-advance, back/pause/next/replay controls, a progress bar, the rotating flight globe, and the welcome scene.

## Setup

```bash
flutter create omar_artan_documentary
cd omar_artan_documentary
# Replace lib/, pubspec.yaml and this README with the files from this folder
mkdir -p assets/images
# Add your licensed images (see list below)
flutter pub get
flutter run
```

## Images to add to `assets/images/`

The app shows a placeholder for any missing file, so it will still run without them.

| File | Used in |
|---|---|
| `intro_bg.jpg` | Chapter 01 background |
| `omar_portrait.jpg` | Person frame in chapters 01, 03, 04, 07, 08 |
| `miami_bg.jpg` | Chapter 03 background |
| `denied_bg.jpg` | Chapter 04 background |
| `home_bg.jpg` | Chapter 06 background |
| `omar_welcome.jpg` | Chapter 06 welcome photo (your licensed photo) |
| `uefa_bg.jpg` | Chapter 07 background |
| `final_bg.jpg` | Chapter 08 background |

Use only images you have a licence to use. The original HTML hot-linked press photos from third-party publishers. Those are not included here.

## Notes

- **Globe:** drawn in code with `CustomPainter` and real city coordinates. No textures or internet access are needed.
- **Text and data:** all chapter text is in `lib/data/film_scenes.dart`.
- **Welcome tag:** the chapter 06 tag says "REAL ASSOCIATED PRESS FOOTAGE". Change it in `film_scenes.dart` so it matches the real source of the photo you add.
- **Layout:** built for phone portrait. The visual sits above the text panel.
- **Requirements:** Dart 3 / Flutter 3.10 or newer (uses records and `MediaQuery.sizeOf`).
# omar-artan
