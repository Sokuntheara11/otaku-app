# Run Otaku on an Android x86_64 Emulator

This project ships only the Dart sources (`lib/`, `pubspec.yaml`, `assets/`).
You must generate the Android platform folder once, then run.

## 1. Prerequisites

- Flutter SDK ≥ 3.19  (`flutter --version`)
- Android Studio with:
  - **Android SDK Platform 34**
  - **Android SDK Build-Tools**
  - **Android Emulator**
  - A system image: **"Android 14 (API 34) — x86_64"** (Intel/AMD) or
    **"Android 14 (API 34) — arm64-v8a"** (Apple Silicon)

## 2. Create the Android platform folder

From inside the project root (the folder with `pubspec.yaml`):

```bash
flutter create . --platforms=android --org com.otaku
flutter pub get
```

This generates `android/` with Gradle, manifest, and Kotlin runner — Flutter's
default scaffold already supports the `x86_64` ABI, which is what the
**android-x64** emulator uses.

## 3. Internet permission (Jikan API)

Open `android/app/src/main/AndroidManifest.xml` and add this line **inside the
`<manifest>` tag, above `<application>`**:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Without it, `http` calls to `api.jikan.moe` will fail on a real device or
release build.

## 4. Start the x86_64 emulator

List AVDs, then boot one:

```bash
flutter emulators
flutter emulators --launch <your_x86_64_avd_id>
```

Or launch it from Android Studio → **Device Manager**.

Verify Flutter sees it:

```bash
flutter devices
# Expect a line like:
# sdk gphone64 x86 64 (mobile) • emulator-5554 • android-x64 • Android 14 ...
```

## 5. Run the app

```bash
flutter run -d emulator-5554
```

Or target the ABI explicitly:

```bash
flutter run --target-platform android-x64
```

## 6. Build an x86_64 APK (optional)

```bash
flutter build apk --target-platform android-x64 --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

## Troubleshooting

- **"No connected devices"** → emulator not booted; run `adb devices`.
- **`SocketException` / blank lists** → missing `INTERNET` permission (step 3).
- **Gradle "minSdk" error** → open `android/app/build.gradle` and set
  `minSdk = 21` (Jikan + cached_network_image work fine on API 21+).
- **`NDK` ABI errors** → ensure your AVD image ABI matches
  `--target-platform`. android-x64 needs an **x86_64** system image.
