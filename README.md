
name: SAYAOGA DESIGN STUDIO Android APK

on:
  workflow_dispatch:
  push:
    branches:
      - main

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Get source code
        uses: actions/checkout@v4

      - name: Install Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Generate Android project files
        run: flutter create --platforms=android .

      - name: Install dependencies
        run: flutter pub get

      - name: Remove generated template test
        run: rm -f test/widget_test.dart

      - name: Check project
        run: flutter analyze

      - name: Build Android APK
        run: flutter build apk --release

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: SAYAOGA-DESIGN-STUDIO-APK
          path: build/app/outputs/flutter-apk/app-release.apk
          
