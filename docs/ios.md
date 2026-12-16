# UNIO for iOS

The same Flutter source supports Android and iOS. The iOS validation workflow builds an unsigned device app on macOS, runs analysis and tests, and uploads a ZIP for inspection. This ZIP is NOT installable on an iPhone.

## Installation path
1. Enroll in the Apple Developer Program and register a unique bundle identifier (proposed: com.unio.unio, subject to availability).
2. Register that iOS app in the existing Firebase project. Set FIREBASE_IOS_API_KEY and FIREBASE_IOS_APP_ID in GitHub Actions variables, alongside FIREBASE_PROJECT_ID and FIREBASE_SENDER_ID. Enable email/password and deploy tested Firestore rules.
3. Configure signing in Xcode with the owner's Apple team and distribution provisioning profile. Do not commit certificates, private keys or App Store Connect API keys.
4. Build a signed IPA and upload to App Store Connect for TestFlight. Internal testers must be eligible App Store Connect users; external testing may require Beta App Review.

For local development on a Mac, generate the iOS project with flutter create --platforms=ios --project-name unio --org com.unio . and open ios/Runner.xcworkspace after installing pods. Select your team and device in Xcode.

Current limitations: no live Firebase configuration, no verified signed build, no automatic translation yet. Cards Lab is a local preview only. Do not invite external users until security and live messaging tests pass.
