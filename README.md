# Mana AI Video — Phase 2

This package adds a FastAPI backend and Flutter HTTP client.

## Run backend
cd backend
python -m pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000

## Run Flutter
flutter pub get
flutter run

For Android emulator the sample uses http://10.0.2.2:8000.
For a physical phone, replace `baseUrl` with the computer/server's reachable
HTTPS address.

## Production pipeline
Implement these backend stages:
1. Prompt -> structured scenes.
2. Scene prompts -> video clips.
3. Telugu TTS -> narration.
4. Generate/choose music.
5. Burn subtitles.
6. FFmpeg render -> MP4.
7. Upload to object storage.
8. Return a signed video URL.
9. Add authentication, quotas, moderation, retries and job progress.
