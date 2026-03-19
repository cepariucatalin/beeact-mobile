# BeeACT Backend on Render

## Varianta rapida

Foloseste fisierul:

- `backend/render.yaml`

Acesta creeaza:

- un `Web Service` pentru API
- o baza PostgreSQL gestionata de Render

## Pasii

1. impinge proiectul intr-un repository Git
2. intra in Render
3. alege `New +`
4. alege `Blueprint`
5. conecteaza repository-ul
6. selecteaza fisierul `backend/render.yaml`

## Variabile importante

Render va genera automat:

- `JWT_SECRET_KEY`
- `JWT_REFRESH_SECRET_KEY`
- `DATABASE_URL`

Tu trebuie sa completezi:

- `CORS_ORIGINS`
- `OPENAI_API_KEY` daca vrei raspunsuri AI reale

### Exemplu CORS pentru Netlify

```text
["https://beeact-beta.netlify.app"]
```

## URL backend

Dupa deploy, Render iti va da un URL de forma:

```text
https://beeact-api.onrender.com
```

Acesta trebuie folosit pentru build-ul web:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://beeact-api.onrender.com
```

## Observatii

- scriptul de start foloseste acum `PORT` din Render
- migratiile Alembic ruleaza automat la pornire
- pentru beta simpla nu ai nevoie de Redis separat
