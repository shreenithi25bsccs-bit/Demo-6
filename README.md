# HobbyHunt

A friendly hobby-discovery app for people who feel bored or stuck and want a calming,
creative break. HobbyHunt helps users try beginner-friendly activities and reflect on
what they enjoy.

## Features

- Explore six creative activities: Drawing, Mandala Art, Makeup Artist, Dream Room
  Designer, Garden Creator, and Cute Pet Creator.
- Try interactive studios, including free drawing, flower mandala coloring, and makeup
  tools.
- Take a short Vibe Quiz to find a hobby suggestion.
- Follow seven-day beginner challenges and low-cost starter lists.
- Save creations, record moods, and review activity progress.
- Use local profiles without a sign-up or login; saved data stays on the device.

## Run the app

In PowerShell, from this folder:

```powershell
Set-Location .\Source-Code
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8091
```

## Build the Android APK

From `Source-Code`, run:

```powershell
flutter build apk --release
```

The build output is `Source-Code\build\app\outputs\flutter-apk\app-release.apk`.
The APK prepared for sharing is in `apk\HobbyHunt.apk`.

## Project folders

- `Source-Code\` - Flutter application source, tests, and build configuration.
- `apk\` - APK file and its sharing notes.