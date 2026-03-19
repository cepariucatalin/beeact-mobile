# BeeACT Beta Deploy

## Recomandare pentru azi

- frontend web: `Netlify`
- backend API: `Render`

Aceasta este varianta cea mai rapida pentru o beta publica.

## 1. Frontend web

Build-ul este deja generat in:

- `build/web/`

### Varianta cea mai rapida

1. intra in Netlify
2. alege `Add new site`
3. foloseste deploy manual
4. urca folderul `build/web/`

Configuratii deja pregatite:

- `netlify.toml`
- `web/_redirects`

Acestea ajuta pentru routing de tip SPA.

## 2. Backend API

Publica folderul `backend/` pe Render ca `Web Service`.

### Setari recomandate

- Environment: `Docker`
- Root directory: `backend`
- Health check path: `/health`

### Variabile minime de mediu

- `ENVIRONMENT=production`
- `DEBUG=false`
- `DATABASE_URL=<postgres connection string>`
- `JWT_SECRET_KEY=<valoare sigura>`
- `JWT_REFRESH_SECRET_KEY=<valoare sigura>`
- `CORS_ORIGINS=["https://DOMENIUL-TAU-NETLIFY.netlify.app"]`
- `RATE_LIMIT_ENABLED=true`

### Observatii

- backend-ul foloseste limiter in memorie, deci pentru beta simpla nu ai nevoie de Redis separat
- daca folosesti OpenAI in beta:
  - `OPENAI_API_KEY=<cheia ta>`

## 3. Legarea frontend-ului la backend

Ai doua variante:

### Varianta A

Construiesti din nou frontend-ul cu backend explicit:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://api-beta-beeact.onrender.com
```

apoi urci din nou `build/web/` pe Netlify.

### Varianta B

Pui frontend-ul si backend-ul pe acelasi domeniu sau reverse proxy.

In cazul acesta, versiunea web poate folosi automat acelasi host.

## 4. Checklist beta live

1. backend public raspunde la `/health`
2. frontend public se deschide in browser
3. login functioneaza cu backend-ul public
4. QR/manual flow functioneaza
5. AI features au cheia OpenAI sau merg pe heuristic fallback

## 5. Conturi existente de test

- `scenario.20260318@example.com`
- `StrongPass123`

- `demo@example.com`
- `StrongPass123`
