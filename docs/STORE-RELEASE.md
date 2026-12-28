# Release to the App Store and Google Play

The Store builds workflow proves that both platforms compile and that the iOS
app starts in a simulator. Its outputs are unsigned and cannot be uploaded.

## iOS (needs a Mac and the Apple Developer account)

1. Register the bundle ID `com.bookchaowalit.goaltracker` and create the app in App Store Connect.
2. Sign in to Xcode with the account that owns team `TVTYQ349MR`.
3. `flutter build ipa --release`
4. Upload `build/ios/ipa/*.ipa` with Transporter, then test it in TestFlight.

The app is iPhone only, so no iPad screenshots are needed.

## Android

1. Put the upload key in the git-ignored `android/key.properties` (see RELEASE-SIGNING.md).
2. `flutter build appbundle --release`
3. Upload `build/app/outputs/bundle/release/app-release.aab` to Internal testing.

## Before submitting

- Fill in both consoles from [STORE-LISTING.md](../STORE-LISTING.md).
- Install the TestFlight and Internal testing builds on real phones.
- Raise `version` in `pubspec.yaml` for every upload.
