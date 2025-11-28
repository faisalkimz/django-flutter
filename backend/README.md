# Pet Adoption Backend

REST backend powering the Flutter pet adoption experience.

## Getting Started

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate      # On macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_demo_data
python manage.py runserver
```

### Demo Credentials

- Username: `demo_user`
- Password: `demo1234`
- Token endpoint: `POST /api/auth/token/` with username/password

## API Overview

| Endpoint | Description |
| --- | --- |
| `GET /api/categories/` | Pet categories (dog, cat, etc.) |
| `GET /api/tags/` | Tag metadata for chips |
| `GET /api/pets/` | Pet list (filters: `?category=dog`, `?featured=true`, `?q=luna`) |
| `GET /api/pets/:id/` | Pet detail with media gallery |
| `GET/POST /api/favorites/` | Manage favorites (requires token auth) |

All responses are JSON and shaped for the Flutter UI (chips, hero images, etc.).

