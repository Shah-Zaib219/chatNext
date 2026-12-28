# ChatNest

One-to-one realtime chat app built with Flutter, GetX and Firebase.

- Sign up, log in, password reset, log out
- Realtime messages with sent/seen ticks, typing, online / last seen
- Delete your own message for both users
- Search users by name or email
- Notifications tab with unread badge, and push notifications (Android)

## Run

```
flutter pub get
flutter run
```

Push notifications are sent by the small Node server in `server/`
(needs the Firebase admin key in that folder; never commit it):

```
cd server
npm install
npm start
```

## Test

Unit and widget tests:

```
flutter test
```

Full app test on an Android emulator. It uses the local Firebase emulators,
not the real project (Firebase CLI and Java 21+ needed):

```
firebase emulators:start --only auth,firestore,database --project sv-batch-1
flutter test integration_test --dart-define=USE_FIREBASE_EMULATOR=true
```

Tap **Allow** when Android asks for notification permission, otherwise the
messages stay unread behind the dialog and the test fails.

## Security rules

`database.rules.json` and `firestore.rules` are the rules the app expects.
Before publishing, compare them with the live rules in the Firebase Console:
deploying replaces everything that is there.
