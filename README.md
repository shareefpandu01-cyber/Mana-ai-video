# Mana AI Video — Complete Starter

Included:
- Email signup/login
- User session token
- 100 starter credits
- 10-credit generation charge
- My Videos / History
- Story, Comedy, Education, News, Music, Business, Family, Cartoon, Shorts
- Style + voice selection
- Backend API ready for a real video provider

## Run backend
cd backend
python -m pip install -r requirements.txt
copy .env.example to .env
uvicorn main:app --reload --host 0.0.0.0 --port 8000

## Run Flutter
flutter pub get
flutter run

## Important
This is a complete application starter, not a hosted production service. The `/api/generate`
endpoint currently creates a job record; connect your chosen video provider and background
worker there. Add a real payment gateway/webhook instead of the development credit endpoint.
Use HTTPS, secure password hashing (bcrypt/argon2), JWT/session expiry, a real database,
object storage, moderation, queues, rate limits, backups and monitoring before public launch.
