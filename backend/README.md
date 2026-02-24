Backend (FastAPI)

Start the backend:

```bash
cd backend
python -m venv .venv
.venv\\Scripts\\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

Endpoints
- `GET /health` - healthcheck
- `POST /analyze_url` - JSON {"url": "https://..."}
