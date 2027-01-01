# Agri Hire

Wage workers hiring application.

## Tech Stack
- **Frontend:** Flutter
- **Backend:** Node.js
- **Database:** MongoDB
- **Deployment:** Render

## Project layout
- `frontend/` — Flutter app; `http` is installed for API requests. The splash logo and animation are in `frontend/assets/images/` and `frontend/assets/videos/`.
- `backend/` — Express API with Mongoose, dotenv, CORS, and Helmet.

## Customer app

The home screen has a top-left menu with My Profile, Book Worker, My Booking,
Booking History, Payment and Transaction, Settings, and Logout. Book Worker,
My Booking, Booking History, and Payment and Transaction show a "coming soon"
screen for now. Settings opens a sub-menu with Language, Help & Support, Terms
and Conditions, Privacy Policy, and About AgriHire. Support contact details are
placeholders, and the Terms, Privacy Policy and About text are drafts that need
legal review.

Profile photos are resized in the app (maximum 700 KB) and stored in MongoDB
with the customer record, so Firebase Storage is not required.

## States

AgriHire opens in Kerala only. Admins enable or disable states in the **States**
section of the admin page. Disabled states are hidden in the app, and existing
workers and customers registered there are blocked until the state is enabled
again.

## Workers

On the role screen, **I'm a Worker** opens **Worker Login** with two options:

- **Apply:** name, mobile number, email (optional), age (18–65), state,
  district, PIN code, one or more work types, and a verification date. One mobile
  number can hold one application; rejected applicants can apply again.
- **Login:** mobile number and Firebase OTP. Only approved workers get in.

Work types are listed in `backend/models/WorkerApplication.js`.

### Verification slots

- Each work takes 20 minutes, from 9 AM to 6 PM with lunch from 1 to 2 PM, so a
  venue can check 24 works a day.
- A district has up to three venues, each with its own timetable. Admins add
  them on the admin page; booking is closed in districts without one.
- Slots are allotted automatically at the venue nearest to the worker's PIN code,
  then at the next nearest one if the works do not fit before 6 PM. A date is
  shown as unavailable when no venue has room.
- Dates are the next 30 days, Monday to Saturday. Time left by a rejected or
  deleted worker stays empty.

The nearest venue is estimated from PIN code digits, not road distance. The admin
page's district list, `backend/public/admin/districts.json`, is written by the
location data script below.

Approved workers see their application number as their worker ID. They can
edit their profile, verify a new sign-in number by OTP, and save availability
for today and future dates. Dates are interpreted in Indian time. The worker
settings menu shares the customer language and information pages; newly added
worker-specific screens are currently in English.
After the first worker sign-in, the profile is tied to that Firebase identity.
If the identity is deleted or replaced, support must resolve the link rather
than transferring the profile based only on a recycled phone number.

A worker's profile lists only verified works. **Apply for other works** books a
new verification for the rest (one request at a time); the worker stays approved
while waiting.

Work, work history, payment history, notifications, and customer booking are
coming soon. Availability is saved but is not yet visible to customers.
There are no work assignments yet, so assigned-day locking is not implemented;
the booking workflow must enforce that lock atomically before it is launched,
and must show only workers whose account is `active`.

## Admin page

Open `/admin` on the API server (locally `http://localhost:3000/admin`) and sign
in with `ADMIN_EMAIL` and `ADMIN_PASSWORD` from `backend/.env` or Render. Never
commit them. It has four sections: Applications, Venues, Customers and States.

| Status | Meaning | Admin actions |
| --- | --- | --- |
| INITIATED | Worker submitted the form; a slot is already booked | Send confirmation, New date, Reject |
| PENDING | Confirmation sent, awaiting verification | Approve the passed works, New date, Reject |
| APPROVED | Verified; the worker can log in | Approve, reschedule or reject requests for more works |
| REJECTED | Not approved; the reason is sent | |

If a worker misses verification, **New date** books another automatic slot and
sends the confirmation, without a fresh application. The missed time stays empty.

Workers and customers can also be managed at any time:

| Action | Effect |
| --- | --- |
| Hold | Can sign in and view, but cannot change anything |
| Suspend | Cannot use the account |
| Restore | Back to normal |
| Delete | Permanently erased; the same number can register again |

### Worker messages

Each status change prepares a message. Without setup, the admin page offers
**WhatsApp** and **SMS app** buttons with the text filled in. To send SMS
automatically, use the free, open-source [SMSGate](https://sms-gate.app) app,
which sends from an Android phone's own SIM (your plan's SMS charges and daily
limit apply):

1. Install SMSGate on the phone and allow the SMS permission.
2. Turn on **Cloud Server** and start the service.
3. Copy the username and password shown in the app into `SMSGATE_USERNAME` and
   `SMSGATE_PASSWORD`, then restart the API.

In Cloud mode, messages and phone numbers pass through SMSGate's server.

## Languages

After login, customers can use English, Hindi, Kannada, Malayalam, Tamil,
Telugu, Marathi, Bengali, Gujarati, Punjabi, Odia, Urdu, or Assamese. The choice
is saved on the customer's account. Screens before login are in English, as are
district, city and village names. Have native speakers review the translations.

All text is in `frontend/lib/l10n/app_<code>.arb`. Add new text to
`app_en.arb` and every other ARB file, then run `flutter gen-l10n` in
`frontend/`. To add a language, also list it in
`frontend/lib/core/l10n/app_language.dart` and in `backend/models/Customer.js`.

## Location data

State, district, city/town, village/panchayat and hamlet/locality lists are
bundled in `frontend/assets/locations/`:

- States, districts, cities and villages: Government of India
  [Local Government Directory](https://lgdirectory.gov.in) through
  [ramSeraph/opendata](https://ramseraph.github.io/opendata/lgd/).
- Rural hamlets: Jal Jeevan Mission habitations through
  [india-geodata](https://github.com/yashveeeeeeer/india-geodata).
- Localities: post office names from [GeoNames](https://www.geonames.org)
  postal codes, licensed under
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

To refresh them, run this from `frontend/`:

```
pip install pyarrow certifi
python tool/generate_location_data.py
```

The habitation download is pinned by checksum in the script. Update
`HABITATIONS_SHA256` when its source publishes a new file.

## Run locally
1. Install Flutter and Node.js.
2. Start a local MongoDB instance, or use a MongoDB Atlas connection string.
3. Copy `backend/.env.example` to `backend/.env` and set `MONGODB_URI`.
4. In `backend/`, run `npm install` and then `npm run dev`. The API listens on port 3000 by default; `GET /health` checks it.
5. In `frontend/`, run `flutter pub get` and then `flutter run`.

## Deploy to Render

The root `render.yaml` deploys the Node.js API as a Web Service and the Flutter
web app as a Static Site. Push this repository to GitHub, then in Render choose
**New → Blueprint**, connect the repository, and deploy the Blueprint. Render
will prompt for these environment variables; enter them in Render only, never
commit them:

- `MONGODB_URI`: the MongoDB Atlas connection string for the production database.
- `FIREBASE_PROJECT_ID`: the Firebase project used by the app.
- `FIREBASE_SERVICE_ACCOUNT_JSON`: the complete Firebase Admin service-account
  JSON. Keep this credential private.
- `ADMIN_EMAIL` and `ADMIN_PASSWORD`: the sign-in for the admin page at
  `https://<api-service>.onrender.com/admin`. Use a long password in production.
- `SMSGATE_USERNAME` and `SMSGATE_PASSWORD`: optional, for automatic SMS.

Allow the API service's outbound IP addresses in MongoDB Atlas **Network
Access**. Render supplies `PORT` to the backend. The Flutter site build uses
Flutter 3.50.1 (Dart 3.14) and gets the HTTPS API URL from the API service
automatically.

After deployment, add the Flutter site's `onrender.com` hostname (and any
custom domain) to Firebase **Authentication → Settings → Authorized domains**.
Check the API at `https://<api-service>.onrender.com/health` and open the
Flutter site's `onrender.com` URL to verify the app.

The Blueprint uses Render's free Web Service plan for the API. Free API services
spin down after inactivity and can take about a minute to wake up; switch the
API service to a paid plan if continuous availability is required.
