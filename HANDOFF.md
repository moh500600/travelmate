# TravelMate handoff

Updated 2026-12-28 03:18.

## Where things are
- App source: `app/` (Flutter 3.24.5). `lib/theme.dart` holds the palette, `lib/ui.dart` the floating bottom bar, `lib/store.dart` the seed data, `lib/screens/*` the screens.
- Theme: the app's original teal (1.0.x). Do not reintroduce the orange; the owner rejected it.
- Design deck: `/workspace/tm4/build_deck2.py` builds the 15-page A4 PDF (cover, 11 screens, current features ١-١٤, new features ١-٥٩). Output `/workspace/tm4/TravelMate-Design-Teal2.pdf`.
- Release key: `keys/travelmate-release.jks`. Vault entries: «TravelMate release keystore (base64 jks)» and «TravelMate release keystore password». Every build of app 40 must use this key or the bot rejects it. Certificate SHA-1: 19e9375770f7f724ab41b1dea77137b58107b19c.

## Build recipe that works (2 GB box)
```
cd app/android
export JAVA_HOME=/tmp/tools/jdk17 PATH=/tmp/tools/jdk17/bin:/tmp/tools/flutter/bin:$PATH ANDROID_HOME=/tmp/tools/android-sdk
./gradlew :app:compileFlutterBuildRelease -Ptarget-platform=android-arm64 --offline
./gradlew :app:assembleRelease -Ptarget-platform=android-arm64 -Ptarget=lib/main.dart --offline -x lintVitalRelease
```
Rules learned the hard way: kill chrome and stray dart processes first (the build was being OOM-killed), keep `org.gradle.jvmargs=-Xmx640m -XX:MaxMetaspaceSize=256m`, daemon off, workers 1, and run each gradle task as its own foreground command. `flutter build apk` alone times out here.

Output: `app/build/app/outputs/apk/release/app-release.apk` (one APK, arm64 inside).

## State
- 1.0.0 and 1.0.1 are on the bot (app id 40, code `db5nn5m`, https://t.me/appsgoat_bot?start=db5nn5m).
- 1.1.2 is the live release on app 40: clean start, no seed data (one-time migration deletes the old demo rows). sha1 1da8c0611358cdee7d5403a5063a7918ebaa8154, versionName 1.1.2, versionCode 6.
- 1.1.1 was: the 59 features plus the «أدعية السفر» screen (lib/screens/duas.dart). APK sha1 9239d465f153bd3dde636dfe6c7ca219517d371f, versionName 1.1.1, versionCode 5. Previous: 1.1.0 (sha1 44ace3fb3b887666d49ee717cc1656d1ac1b4212, versionCode 4).
- Version bump gotcha: `android/local.properties` carries flutter.versionName/flutter.versionCode. When building with gradlew directly (no `flutter build`), edit those two lines too or the APK keeps the old version.
- Feature code lives in lib/tools.dart (hub + 59 screens) with static data in lib/tools_data.dart; AppState.kv (in lib/store.dart) stores the small feature values as key/value strings.
- Source pushed: no. Repo is public and empty; pushing needs a PAT from the owner's GitHub session (moh500600).

## What is left
1. Source is not pushed yet: the public repo needs a PAT from the owner's GitHub session (moh500600).
2. Six features stay honest placeholders because they need a server, a key or native code: weather, nearest mosque/halal food, OCR of ticket photos, free offline translation, Google Drive backup, home-screen widget, voice input. Each screen states what it needs.
3. No Android emulator on this box: verification is flutter analyze plus the widget smoke test in test/tools_smoke_test.dart (31 screens render clean). A device launch test is still worth doing on the owner's phone.

## Do not
- No secrets in this repo or in commit messages.
- Do not tell the owner a control works when it is appearance-only.
