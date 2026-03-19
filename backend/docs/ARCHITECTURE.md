# Architecture Guide

## Scop

Acest document explică ce face fiecare zonă importantă din backend și cum circulă cererile prin aplicație.

## Fluxul unei cereri

1. O cerere HTTP intră în FastAPI prin `app/main.py`
2. Middleware-urile aplică reguli globale:
   - CORS
   - rate limiting
3. Routerul potrivit din `app/modules/.../router.py` primește cererea
4. Dependency injection oferă:
   - sesiunea de bază de date
   - user-ul autentificat, dacă endpoint-ul este protejat
5. Routerul trimite datele în `service.py`
6. Service-ul aplică logica de business și folosește modelele SQLAlchemy
7. Răspunsul este serializat prin `schemas.py`

## Rolul fiecărui folder

### `app/`

Rădăcina aplicației FastAPI.

### `app/main.py`

Punctul de intrare al API-ului.

Responsabilități:
- creează instanța FastAPI
- înregistrează middleware-urile
- atașează toate routerele
- expune endpoint-ul `/health`

### `app/config.py`

Definește clasa `Settings` bazată pe `pydantic-settings`.

Responsabilități:
- citește variabilele din `.env`
- expune URL-ul de conectare la PostgreSQL
- oferă configurări centralizate pentru JWT, Redis, CORS și rate limiting

### `app/database.py`

Gestionează stratul SQLAlchemy.

Responsabilități:
- definește `Base` pentru toate modelele ORM
- configurează naming convention pentru constrângeri
- creează engine-ul SQLAlchemy
- oferă `SessionLocal` pentru lucrul cu baza de date

### `app/dependencies.py`

Conține dependency injection pentru FastAPI.

Responsabilități:
- furnizează sesiunea DB
- validează token-ul JWT din header
- întoarce user-ul autentificat curent

### `app/core/`

Conține infrastructura comună aplicației.

Fișiere importante:
- `auth.py`: creare și decodare token-uri JWT
- `security.py`: hash și verificare parole cu bcrypt
- `exceptions.py`: excepții HTTP reutilizabile
- `logging.py`: configurare logging
- `rate_limiter.py`: middleware pentru limitarea numărului de cereri

### `app/models.py`

Conține modelele shared care nu aparțin direct unui singur modul de business.

În acest proiect:
- `WeatherCache`

### `app/modules/`

Conține modulele de business.

Fiecare modul are aceeași structură:
- `models.py`: tabelele SQLAlchemy
- `schemas.py`: request/response models Pydantic
- `router.py`: endpoint-urile FastAPI
- `service.py`: logica de business

### `app/modules/users/`

Responsabilități:
- modelul `User`
- schema-urile pentru register/login/me
- generarea răspunsurilor de autentificare
- serviciul pentru creare user și autentificare
- `auth_router.py` pentru endpoint-urile auth

### `app/modules/apiaries/`

Responsabilități:
- managementul stupinelor unui user
- ownership pe resurse
- CRUD minimal pentru apiaries

### `app/modules/hives/`

Responsabilități:
- managementul stupilor
- validare că stupul aparține unui apiary al user-ului curent

### `app/modules/inspections/`

Responsabilități:
- logarea inspecțiilor
- listarea inspecțiilor unui stup
- generarea unor alerte simple în funcție de starea coloniei

### `app/modules/treatments/`

Responsabilități:
- înregistrarea tratamentelor
- listarea tratamentelor per stup

### `app/modules/varroa/`

Responsabilități:
- raportarea infestării cu varroa
- calculul intensității varroa
- generarea datelor pentru heatmap

### `app/modules/alerts/`

Responsabilități:
- stocarea alertelor
- listarea alertelor active
- creare alerte din alte servicii

### `app/modules/maps/`

Responsabilități:
- agregare date de hartă pentru apiaries
- agregare date pentru heatmap varroa

### `app/modules/analytics/`

Conține funcții pure de analiză.

Fișiere:
- `health_score.py`
- `swarm_prediction.py`

### `app/integrations/`

Punctele de extensie pentru servicii externe.

Fișierele actuale sunt placeholder-e pentru:
- Weather API
- Mapbox
- Firebase notifications

### `app/utils/`

Helper-e și validări reutilizabile.

## De ce există service layer

Service layer-ul separă endpoint-urile HTTP de logica de business.

Asta ajută pentru:
- testare mai simplă
- cod mai clar
- evitarea logicii amestecate direct în routere
- extensibilitate când apar reguli noi

## De ce există schemas separate de models

Modelele SQLAlchemy reprezintă tabelele din baza de date.
Schema-urile Pydantic reprezintă contractul API.

Separarea lor permite:
- validare clară de input
- control asupra câmpurilor expuse
- evitare de scurgeri de date sensibile, cum ar fi `password_hash`
