# AgriHire Flutter App

The Android app supports separate Customer and Worker entry points. Customer
phone verification uses Firebase Authentication; customer accounts and profile
data are stored in the existing Node.js/MongoDB API.

## Firebase Console setup

1. Create or select a Firebase project and register an Android app with package
   name `com.example.agri_hire` (the current `applicationId`).
2. Download `google-services.json` into `frontend/android/app/`. This file is
   ignored by Git and must not be committed.
3. In **Authentication → Sign-in method**, enable **Phone**. From
   `frontend\android`, run `.\gradlew signingReport`; add the debug and release
   SHA-1 and SHA-256 fingerprints to the Android app settings. Configure the
   allowed SMS regions for your intended users.
4. For safe OTP testing, add Firebase test phone numbers and their fixed test
   codes under the Phone provider settings. Real devices need a valid Android
   app signature and Firebase's app-verification setup.
5. Enable Firebase Storage if profile photos are needed. In **Storage → Rules**,
   restrict access to the signed-in user's own profile images:

   ```text
   rules_version = '2';
   service firebase.storage {
     match /b/{bucket}/o {
       match /customers/{uid}/{fileName} {
         allow read: if request.auth != null && request.auth.uid == uid;
         allow write: if request.auth != null
           && request.auth.uid == uid
           && fileName.matches('profile\\.(jpg|jpeg|png|webp)')
           && request.resource.size < 5 * 1024 * 1024
           && request.resource.contentType.matches('image/(jpeg|png|webp)');
       }
     }
   }
   ```
6. In **Project settings → Service accounts**, create a Firebase Admin service
   account key. Keep it outside the repository. Set `FIREBASE_PROJECT_ID` and
   `GOOGLE_APPLICATION_CREDENTIALS` in `backend/.env`, or provide the service
   account JSON through the hosting provider's secret environment variables.
   The backend uses Admin SDK token verification; the mobile app never receives
   the service-account key.

The Google Services Gradle plugin is applied when `google-services.json` exists.
Keep this Android config file in place; the generated `firebase_options.dart`
provides the runtime Firebase options used by Android and Chrome.

## Run in Chrome

Register a Web app (`</>`) in the same Firebase project. Ensure `localhost` is
listed under **Authentication → Settings → Authorized domains**, then generate
the platform options from `frontend/`:

```powershell
dart pub global run flutterfire_cli:flutterfire configure --project=your-project-id --platforms=android,web
```

Select the existing Android app and the registered Web app. This generates
`lib/firebase_options.dart`, which initializes Firebase for Chrome as well as
Android. The Android `google-services.json` does not configure Chrome.

## Run locally

Start the backend from `backend/` with `npm run dev`. Keep the existing
`MONGODB_URI` setting and add the Firebase Admin values described above. The
backend retries its initial MongoDB connection with increasing delays and
Mongoose automatically reconnects after a connection drops.

MongoDB Atlas keeps database records across backend restarts. For Atlas
connectivity, keep the cluster running and allow the backend machine's current
public IP in **Network Access → IP Access List**. A deployed backend should use
its hosting provider's static outbound IP or private networking instead of a
developer computer's address. Copy the URI from **Connect → Drivers** into
`backend/.env`; never commit it or share it publicly. Keep the backend process
running locally during testing, or deploy it to an always-on server for
continuous availability.

Then run the app from `frontend/`:

```powershell
flutter pub get
flutter run
```

The Android emulator uses `http://10.0.2.2:3000` for the local API by default.
For a physical device, use the development computer's LAN address; for
production, use an HTTPS API URL:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

The emulator's local HTTP allowance is limited to Android debug builds.

Customer address suggestions are bundled with the app (see "Location data" in
the root README) and work offline. Customers can enter their city, town,
village, hamlet or locality manually when it is not listed.

## Customer account flow

Firebase verifies the phone number and restores its persisted session.
`POST /api/customer/session` verifies the Firebase ID token on the server and
idempotently returns or creates the customer's MongoDB account and permanent
`AGR-CUS-XXXXXX` number. Profile details are saved through the authenticated
customer API. If the API is offline after sign-in, the app keeps the Firebase
session and shows a retry screen rather than signing the customer out.

## Worker account flow

Workers apply without signing in (`POST /api/worker/applications`). Once the
admin approves them, **Login** verifies their number with Firebase OTP and
`POST /api/worker/session` returns the account. Because customers and workers
share Firebase phone sign-in, the app remembers which login screen was used.

Run Flutter widget tests with `flutter test` and backend tests with `npm test`.
