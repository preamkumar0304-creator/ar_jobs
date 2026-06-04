# ar_jobs

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Google Sign-In on Installed APK

If Google Sign-In works with `flutter run` but fails on a shared/installable APK, the release signing fingerprint is usually missing in Firebase.

1. Confirm app id in Android is `com.app.ar_jobs`.
2. Add both debug and release SHA-1/SHA-256 to Firebase Project Settings > Your apps > Android app.
3. Download a fresh `android/app/google-services.json` from Firebase and replace the old file.
4. Rebuild the APK/AAB and install again.

Useful commands:

```powershell
# Debug key SHA-1
keytool -list -v -alias androiddebugkey -keystore $env:USERPROFILE\.android\debug.keystore -storepass android -keypass android | Select-String -Pattern 'SHA1:'

# Release key SHA-1 (this project keystore)
keytool -list -v -alias upload -keystore android\app\upload-keystore.jks -storepass Arjobs -keypass Arjobs | Select-String -Pattern 'SHA1:'
```
