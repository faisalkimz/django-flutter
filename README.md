# Furry Favorite – Flutter + Django

Pet adoption experience matching the provided UI concept. The repository contains:

- `backend/` – Django REST backend (DRF) serving categories, pets, and favorites.
- `flutter_app/` – Flutter client mirroring the three showcased screens (onboarding, home, detail) and consuming the backend APIs.

## Backend Quickstart

See the more detailed guide in [`backend/README.md`](backend/README.md).

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate  # macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_demo_data
python manage.py runserver
```

- Demo login: `demo_user` / `demo1234`
- Obtain token: `POST http://localhost:8000/api/auth/token/`

## Flutter App

```bash
cd flutter_app
flutter pub get
flutter run   # Uses 10.0.2.2 for Android emulator; override via --dart-define=API_BASE_URL=http://<host>:8000/api
```

Key screens:

- `OnboardingScreen` – hero cat image + CTA.
- `HomeScreen` – search, category chips, featured carousel, nearby list.
- `PetDetailScreen` – hero banner, stat chips, tags, call-to-action.

Automated checks:

```bash
cd flutter_app
flutter analyze
flutter test
```

## Integration Notes

- The Flutter app expects the backend to be reachable at `http://10.0.2.2:8000/api` (Android) or `http://localhost:8000/api` (web/desktop). Change this via `--dart-define=API_BASE_URL=<url>`.
- Seed data mirrors the UI mock (husky “Luna”, tabby “Oliver”, etc.) so the cards render with real content immediately.

