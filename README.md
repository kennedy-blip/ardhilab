# ArdhiLab

Offline-first Flutter application for soil texture diagnostics, acidity screening, plot records and crop nutrient planning.

## Stack
- Dart + Flutter (Android and Flutter WebAssembly)
- Pure Dart soil and nutrient calculation engine
- SharedPreferences local persistence (Android preferences / browser storage)
- Responsive Material 3 UI with three themes

## Run locally
```bash
flutter pub get
flutter run
```

## Flutter WebAssembly / Vercel
```bash
flutter config --enable-web
flutter build web --wasm --release
```
Deploy the `build/web` directory. Vercel is configured to install the stable Flutter SDK using `scripts/install_flutter.sh`, then run `scripts/build_web.sh`.

## Android release
```bash
flutter build apk --release
```
APK output: `build/app/outputs/flutter-apk/app-release.apk`.

GitHub Actions runs formatting, analysis, tests, WebAssembly build and Android APK build. Push a tag such as `v1.0.0` to publish the APK as a GitHub Release asset.

## Important agronomic limitations
Texture class uses a rule-based approximation of the USDA texture triangle and ambiguous boundary combinations should be confirmed against the full triangle. Lime screening is a flag only: soil pH alone does not determine lime requirement. A valid rate needs buffer pH or exchangeable acidity, target pH, sampling depth and lime quality / effective calcium carbonate equivalent.

The crop coefficients are starter planning assumptions for software demonstration, not official Kenya Ministry of Agriculture recommendations or validated nutrient removal functions. Before farm use, replace them with locally approved recommendations for the crop, variety, agro-ecological zone, yield target, soil test, manure credits and fertilizer grades. Nutrient totals are not fertilizer product weights. The app intentionally avoids generating unsupported DAP / CAN / urea bag quantities or invented market prices.

## Offline data
Plot records are saved locally with SharedPreferences. They are not automatically synchronized or backed up. Browser storage can be cleared by the user or browser, so export / backup should be added before mission-critical deployment.
