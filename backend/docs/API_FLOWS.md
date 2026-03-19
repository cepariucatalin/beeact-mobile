# API Flows

## Authentication

### `POST /api/v1/auth/register`

Creează un user nou.

Primește:
- email
- password
- name
- country

Returnează:
- datele user-ului
- access token
- refresh token

### `POST /api/v1/auth/login`

Autentifică un user existent.

Primește:
- email
- password

Returnează:
- datele user-ului
- access token
- refresh token

### `POST /api/v1/auth/refresh`

Generează o pereche nouă de token-uri pe baza unui refresh token valid.

### `GET /api/v1/auth/me`

Returnează datele user-ului curent autentificat.

Necesită:
- `Authorization: Bearer <access_token>`

## Apiaries

### `GET /api/v1/apiaries`

Returnează toate stupinele user-ului curent.

### `POST /api/v1/apiaries`

Creează o stupină nouă pentru user-ul curent.

### `GET /api/v1/apiaries/{id}`

Returnează o stupină specifică doar dacă aparține user-ului curent.

### `DELETE /api/v1/apiaries/{id}`

Șterge o stupină specifică doar dacă aparține user-ului curent.

## Hives

### `GET /api/v1/hives`

Listează stupii user-ului curent.

Poate fi filtrat după:
- `apiary_id`

### `POST /api/v1/hives`

Creează un stup nou într-o stupină a user-ului curent.

### `GET /api/v1/hives/{id}`

Returnează un stup dacă aparține user-ului curent.

### `DELETE /api/v1/hives/{id}`

Șterge un stup dacă aparține user-ului curent.

## Inspections

### `POST /api/v1/inspections`

Înregistrează o inspecție nouă pentru un stup al user-ului curent.

Notă:
- dacă `brood_frames <= 1`, serviciul generează o alertă de tip `hive_health`

### `GET /api/v1/inspections/{hive_id}`

Listează toate inspecțiile pentru un stup al user-ului curent.

## Treatments

### `POST /api/v1/treatments`

Înregistrează un tratament pentru un stup al user-ului curent.

### `GET /api/v1/treatments/{hive_id}`

Listează tratamentele asociate unui stup.

## Varroa

### `POST /api/v1/varroa/report`

Înregistrează un raport varroa.

Notă:
- intensitatea varroa este calculată ca `mites_count / sample_size * 100`
- dacă intensitatea este mare, serviciul generează o alertă

### `GET /api/v1/varroa/map`

Returnează puncte pentru heatmap:
- latitude
- longitude
- varroa_intensity

## Alerts

### `GET /api/v1/alerts`

Returnează alertele vizibile prin sistem.

## Maps

### `GET /api/v1/map/apiaries`

Returnează punctele de hartă pentru stupinele user-ului curent.

### `GET /api/v1/map/varroa`

Returnează punctele de hartă pentru datele varroa ale user-ului curent.
