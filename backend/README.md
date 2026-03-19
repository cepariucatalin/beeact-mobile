# Beekeeping Intelligence Backend

Backend API pentru o platformă de management apicol construită cu FastAPI, SQLAlchemy 2, PostgreSQL, Redis, JWT și Docker.

## Ce conține proiectul

- autentificare JWT cu `access token` și `refresh token`
- management pentru `apiaries`, `hives`, `inspections`, `treatments`
- raportare `varroa` și date pentru heatmap
- sistem simplu de `alerts`
- analytics pentru `hive health score` și `swarm prediction`
- infrastructură Docker cu `api`, `postgres`, `redis`, `nginx`
- bootstrap Alembic pentru migrații

## Structura principală

- `app/main.py`
  Inițializează aplicația FastAPI, middleware-urile și înregistrează toate routerele.
- `app/config.py`
  Centralizează setările aplicației și citește variabilele din `.env`.
- `app/database.py`
  Definește `Base`, engine-ul SQLAlchemy și sesiunea de DB.
- `app/dependencies.py`
  Conține dependency injection pentru sesiunea DB și user-ul autentificat.
- `app/core/`
  Utilitare de bază: auth, security, logging, exceptions, rate limiting.
- `app/modules/`
  Modulele de business, fiecare cu `models`, `schemas`, `router`, `service`.
- `alembic/`
  Configurația pentru migrații și schema inițială.
- `docker-compose.yml`
  Rulează tot stack-ul local.

## Cum funcționează aplicația

1. Clientul mobil se autentifică prin `/api/v1/auth/register` sau `/api/v1/auth/login`
2. Primește token-uri JWT
3. Trimite `Authorization: Bearer <access_token>` către endpoint-urile protejate
4. Routerele apelează service layer-ul
5. Service layer-ul aplică regulile de business și lucrează cu SQLAlchemy
6. Modelele SQLAlchemy persistă datele în PostgreSQL

## Documentație suplimentară

- `docs/ARCHITECTURE.md`
  Explică rolul fiecărui folder și fluxul intern al backend-ului.
- `docs/API_FLOWS.md`
  Explică endpoint-urile și scenariile principale de utilizare.
- `docs/TESTING.md`
  Explică pașii de validare locală și fluxurile minime de test.
- `docs/FLUTTER_INTEGRATION.md`
  Explică modul corect de consum al backend-ului din aplicația Flutter.

## Local development

1. Copiază fișierul de configurare:

```bash
cp .env.example .env
```

2. Pornește stack-ul:

```bash
docker compose up --build
```

3. Deschide documentația API:

```text
http://localhost/docs
```

Nginx face reverse proxy de pe portul `80` către containerul FastAPI care rulează pe portul `8000`.

## Export OpenAPI

Pentru a exporta contractul OpenAPI într-un fișier JSON:

```bash
PYTHONPATH=/Users/catalincepariu/BeeACT_mobile/backend .venv/bin/python scripts/export_openapi.py
```
