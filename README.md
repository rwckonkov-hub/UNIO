# UNIO

**Anyone. Any language.**

UNIO is an experimental Android messenger focused on communication across languages.

## Current status

**v0.0.1 is only an installable Flutter interface prototype.** It does not yet support user registration, real chats, invitations, or automatic translation. Do not share it as a working messenger.

## Build APK

The GitHub Actions workflow `Android APK` generates an Android debug APK on pushes to `main`.

1. Open **Actions** → **Android APK** → latest successful run.
2. Download artifact `unio-android-debug-apk`.
3. Extract the ZIP and install `app-debug.apk` on an Android device (allow installation from this source).

To build locally, install Flutter and run:

```bash
flutter create --platforms=android --project-name unio --org com.unio .
flutter pub get
flutter run
```

## Next milestone: v0.0.2

Implement Firebase Authentication, private 1:1 chats and invitations. Then add server-side translation with explicit privacy safeguards. Firebase credentials and paid translation APIs are **not configured**.

## Security

Never commit service account keys, credentials or signing keys. The first debug APK is for development only.
