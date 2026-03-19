# Testing Guide

## Ce putem valida rapid

### 1. Validare sintactică

```bash
PYTHONPYCACHEPREFIX=/tmp/beeact_pycache python3 -m compileall backend/app backend/tests backend/alembic
```

Aceasta verifică dacă fișierele Python sunt valide sintactic.

### 2. Pornire locală cu Docker

```bash
cd backend
cp .env.example .env
docker compose up --build
```

### 3. Verificare healthcheck

```text
http://localhost/health
```

Răspunsul așteptat:

```json
{"status":"ok"}
```

### 4. Verificare documentație API

```text
http://localhost/docs
```

## Flux minim de testare manuală

1. `POST /api/v1/auth/register`
2. `POST /api/v1/auth/login`
3. Copiezi `access_token`
4. Apeși `Authorize` în Swagger
5. Testezi:
   - `POST /api/v1/apiaries`
   - `GET /api/v1/apiaries`
   - `POST /api/v1/hives`
   - `POST /api/v1/inspections`
   - `POST /api/v1/varroa/report`
   - `GET /api/v1/varroa/map`

## Ce ar trebui testat mai departe

- ownership între useri diferiți
- expirarea token-urilor
- refresh token flow
- migrații Alembic pe o bază curată
- scenarii de eroare pentru input invalid
