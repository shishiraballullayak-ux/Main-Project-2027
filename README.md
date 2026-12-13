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

## Run locally
1. Install Flutter and Node.js.
2. Start a local MongoDB instance, or use a MongoDB Atlas connection string.
3. Copy `backend/.env.example` to `backend/.env` and set `MONGODB_URI`.
4. In `backend/`, run `npm install` and then `npm run dev`. The API listens on port 3000 by default; `GET /health` checks it.
5. In `frontend/`, run `flutter pub get` and then `flutter run`.

## Deploy the API to Render
Create a Web Service with `backend` as its root directory, `npm install` as the build command, and `npm start` as the start command. Set `MONGODB_URI` in the service's environment variables to your MongoDB Atlas connection string. Render provides the `PORT` value automatically.
