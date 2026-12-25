# HobbyHunt

A friendly hobby-discovery app with six playful activities: Drawing, Mandala Art, Makeup Artist,
Dream Room Designer, Garden Creator, and Cute Pet Creator. Try a quick creative activity without
needing experience or special supplies.

## Run the app

From this folder:

```powershell
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port=8091
flutter run
```

## What you can do

- Draw with a pencil, brush, eraser, color palette, and adjustable brush size.
- Choose from eight flower-rich mandala patterns and color petals by tapping or dragging.
- Get a new daily Mandala prompt and Makeup color theme based on the device's local date.
- Start a fresh drawing, mandala, or makeup look without removing anything already saved.
- Experiment with lipstick, eyeshadow, eyeliner, mascara, blush, highlighter, and foundation on a face template.
- Design a dream room, create a colourful garden, or dress up a cute digital pet.
- Explore a seven-day beginner challenge and a low-cost starter checklist for every hobby.
- Take a six-question quiz for each of the six hobbies, plus a separate six-question Vibe Quiz.
- Save drawings and finished mandalas to **My gallery** on this device. Every save is added
  separately; existing gallery items are not replaced.
- Press **Ctrl+S** in any studio to save the current drawing, mandala, or makeup look.
- After saving a drawing, optionally record how it felt and whether you enjoyed it.
- After saving a mandala, optionally record your color choices, relaxation, and enjoyment.
- After saving a makeup look, optionally record enjoyment and how easy it felt.
- See an Activity completed message after saving and finishing that activity's check-in.
- Save activity quiz answers locally and review quiz results in Progress.
- Choose a mood before and after each activity; recent check-ins stay with the active local profile.
- Browse and filter saved creations for all six activities from each studio's previous-artworks panel
  or My gallery.
- Download saved artwork as a PNG from its preview when using the web app.
- Create local profiles so each person on this device has a separate gallery.
- Let a teacher or visitor try all six hobbies immediately with the no-sign-in Guest profile.
- Review completed activities, saved work, recent moods, and artwork quiz results in Progress.

The browser preview runs at `http://localhost:8091/`; the separate reference at port `8090` is not
changed. The release APK is copied to `../apk/HobbyHunt.1.1.apk`.

The gallery is stored locally on the device and works offline. Clearing browser/app storage or
uninstalling the app can remove locally saved work; use your device's backup options for long-term
protection. Local profiles do not use passwords or sync to other devices.

