# ArdhiLab

Offline-first soil diagnostics, plot registry and nutrient planning for Android and Flutter WebAssembly.

## Requirements
- Flutter stable (Dart 3.6+)
- Android SDK for APK builds

## Run
```bash
flutter pub get
flutter run
```

## WebAssembly web build
```bash
flutter config --enable-web
flutter build web --wasm --release
```
Deploy `build/web` to Vercel. The included `vercel.json` installs Flutter in the build environment.

## Android APK
```bash
flutter build apk --release
```
The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Agronomic safety
Texture classes use the USDA soil texture triangle decision boundaries. Lime and NPK values are transparent planning estimates, not certified prescriptions. Confirm with representative laboratory soil tests, locally validated crop recommendations, extension advice and fertilizer label analysis before field application. Do not infer lime requirement from pH alone.
