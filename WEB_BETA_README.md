# BeeACT Web Beta

## Ce avem acum

- proiectul Flutter are suport `web`
- daca nu setezi `API_BASE_URL`, versiunea web foloseste automat acelasi domeniu din browser
- asta este util cand frontend-ul si backend-ul sunt publicate pe acelasi host

## Build local

```bash
flutter build web --release
```

sau cu backend explicit:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://api.example.com
```

## Publicare rapida

Publici continutul din `build/web/` pe orice hosting static:

- Netlify
- Vercel
- Cloudflare Pages
- Firebase Hosting
- Nginx static

## Varianta recomandata

Pui frontend-ul web si backend-ul pe acelasi domeniu:

- frontend: `https://beta.beeact.app`
- backend API pe acelasi host, servit sub `/api/v1`

In acest caz nu mai trebuie `API_BASE_URL` pentru web.

## Ce mai trebuie pentru beta live

1. un URL public pentru backend
2. daca frontend-ul si backend-ul sunt pe domenii diferite, CORS trebuie configurat explicit
3. un hosting static pentru folderul `build/web/`
