# Flutter Integration Guide

## Scop

Acest document explică cum trebuie consumat backend-ul din aplicația Flutter.

## Base URL

În dezvoltare locală:

```text
http://localhost
```

Sau direct către FastAPI:

```text
http://localhost:8000
```

Toate endpoint-urile principale sunt sub:

```text
/api/v1
```

## Flux de autentificare

### 1. Register

`POST /api/v1/auth/register`

Payload:

```json
{
  "email": "user@example.com",
  "password": "StrongPass123",
  "name": "John Doe",
  "country": "RO"
}
```

Răspuns:

```json
{
  "user": {
    "id": 1,
    "email": "user@example.com",
    "name": "John Doe",
    "country": "RO",
    "created_at": "2026-03-15T12:00:00Z"
  },
  "tokens": {
    "access_token": "jwt-access",
    "refresh_token": "jwt-refresh",
    "token_type": "bearer"
  }
}
```

### 2. Login

`POST /api/v1/auth/login`

Payload:

```json
{
  "email": "user@example.com",
  "password": "StrongPass123"
}
```

### 3. Store tokens

În Flutter:
- salvezi `access_token`
- salvezi `refresh_token`
- îl trimiți pe `access_token` în headerul `Authorization`

Header:

```text
Authorization: Bearer <access_token>
```

### 4. Current user

`GET /api/v1/auth/me`

Folosit la:
- restaurarea sesiunii
- bootstrap profil
- verificarea autentificării la pornirea aplicației

### 5. Refresh token

`POST /api/v1/auth/refresh`

Payload:

```json
{
  "refresh_token": "jwt-refresh"
}
```

## Endpoint-uri utile pentru ecranele Flutter

### Apiaries

- `GET /api/v1/apiaries`
- `POST /api/v1/apiaries`
- `GET /api/v1/apiaries/{id}`
- `DELETE /api/v1/apiaries/{id}`

### Hives

- `GET /api/v1/hives`
- `POST /api/v1/hives`
- `GET /api/v1/hives/{id}`
- `DELETE /api/v1/hives/{id}`

### Inspections

- `POST /api/v1/inspections`
- `GET /api/v1/inspections/{hive_id}`

### Treatments

- `POST /api/v1/treatments`
- `GET /api/v1/treatments/{hive_id}`

### Varroa

- `POST /api/v1/varroa/report`
- `GET /api/v1/varroa/map`

### Alerts

- `GET /api/v1/alerts`

### Maps

- `GET /api/v1/map/apiaries`
- `GET /api/v1/map/varroa`

## Ecrane Flutter recomandate

Ordinea bună de implementare:

1. Login/Register
2. Dashboard
3. Apiaries list
4. Create apiary
5. Hives list
6. Hive details
7. Add inspection
8. Add treatment
9. Varroa report
10. Alerts
11. Map screen

## Structură recomandată în Flutter

Pentru proiectul mobil, o structură bună ar fi:

- `features/auth/`
- `features/apiaries/`
- `features/hives/`
- `features/inspections/`
- `features/treatments/`
- `features/varroa/`
- `features/alerts/`
- `features/maps/`
- `core/network/`
- `core/storage/`

## Modele Flutter importante

Modele de bază pe care le vei avea aproape sigur:

- `UserModel`
- `TokenPairModel`
- `ApiaryModel`
- `HiveModel`
- `InspectionModel`
- `TreatmentModel`
- `VarroaReportModel`
- `AlertModel`
- `ApiaryMapPointModel`
- `VarroaMapPointModel`

## Recomandări tehnice pentru Flutter

- folosește `Dio` sau `http` pentru networking
- folosește interceptor pentru `Authorization` header
- tratează `401` prin refresh flow
- păstrează token-urile în `flutter_secure_storage`
- separă `data source`, `repository`, `state management`

## Ce este deja stabil în backend

- structura principală a endpoint-urilor
- răspunsurile auth
- payload-urile CRUD principale
- ownership pe resurse
- fluxurile de bază validate prin teste

## Ce trebuie verificat înainte de integrarea finală Flutter

- runtime real pe PostgreSQL
- rularea stack-ului complet cu Docker
- URL-ul final folosit de aplicația mobilă
- politica de refresh token în producție
