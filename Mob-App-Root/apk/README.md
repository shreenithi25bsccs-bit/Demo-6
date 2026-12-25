# HobbyHunt

## App Name

**HobbyHunt**

## Description

HobbyHunt is a friendly hobby-discovery app for people who feel bored, stuck, or want a
calming creative break. Users can explore six activities, try beginner-friendly challenges,
record how an activity felt, and notice which hobbies they enjoy. It supports well-being
through creative play; it is not a substitute for professional care.

## 5 Key Features

1. **Six creative activities:** Drawing, Mandala Art, Makeup Artist, Dream Room Designer,
   Garden Creator, and Cute Pet Creator.
2. **Interactive studios:** Color eight flower-style mandala designs by tapping or dragging;
   experiment with makeup including eyeshadow, eyeliner, mascara, blush, highlighter,
   lipstick, and foundation.
3. **Hobby quizzes:** Each activity has a six-question quiz, with a separate six-question
   Vibe Quiz that suggests a hobby match.
4. **Beginner support:** Seven-day challenges and low-cost starter lists help users take
   small, approachable steps.
5. **Personal reflection:** Save artwork, track moods and check-ins, and review activity
   and quiz progress in the local gallery and Progress section.

## Sequence of Coding

1. Define the hobby-discovery goal, target users, activities, and gentle user flows.
2. Build the Flutter app shell, navigation, visual theme, and local profile support.
3. Create the activity studios, including drawing tools, mandala patterns, and makeup controls.
4. Add hobby quizzes, the Vibe Quiz, starter lists, seven-day challenges, and mood check-ins.
5. Add local artwork and progress storage, then verify the app with Flutter analysis and tests.
6. Build the Android release APK from the Flutter source project.

## Technical Aspects

- **Framework and language:** Flutter with Dart.
- **UI:** Material 3 widgets with responsive layouts for mobile and web.
- **Creative tools:** Custom painting and touch/mouse gestures for coloring and studio canvases.
- **Storage:** App data and artwork are stored locally on the device; profiles do not sync
  between devices.
- **Android compatibility:** The current Android configuration has a minimum SDK of 24
  (Android 7.0) and includes ARM 32-bit and 64-bit APK libraries.
- **Web preview:** Run the Flutter web server locally at `http://localhost:8090/`.
- **Build commands** (from this folder in PowerShell):

  ```powershell
  Set-Location ..\Common-Template\Source-Code
  flutter pub get
  flutter build apk --release
  Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\..\apk\HobbyHunt.apk -Force
  ```

- **Signing note:** The current Gradle release configuration uses the Flutter debug signing
  key. This is suitable for testing, but a production keystore is required before public
  distribution or store publication.

## Outcomes

- Users can discover a creative activity that matches their interests.
- Short, hands-on projects provide a low-pressure way to spend a creative break.
- Quiz answers, mood check-ins, and saved work help users reflect on which activities they enjoy.
- Beginner challenges and starter lists make it easier to begin without buying many supplies.

## How the App Reaches the End User

1. Build the Android APK from the `Source-Code` folder.
2. For testing, share the APK through a trusted channel and install it on an Android 7.0+
   device. The user may need to allow APK installation from the app used to open the file.
3. For public distribution, sign the release with a production keystore and publish it through
   an app store or a trusted download page.
4. Users open HobbyHunt and their creations and progress remain on that device. Back up
   anything important before clearing app data or uninstalling.

## Feature Enhancements

- Add more seasonal flower and mandala templates, palettes, and favorites.
- Add more makeup looks, color presets, and accessible skin-tone choices.
- Improve accessibility with larger controls, clearer labels, and additional contrast options.
- Offer optional, private progress summaries and artwork export or sharing.
- Keep new well-being features optional and low-pressure, without streak or notification pressure.
