# Flutter App Scaffold

Scaffold-ul Flutter a fost creat manual pentru a se alinia backend-ului din `backend/`.

## Ce este inclus

- `pubspec.yaml`
- structură de aplicație în `lib/`
- configurare API prin `--dart-define`
- token storage cu `flutter_secure_storage`
- auth flow de bază
- dashboard simplu care citește `apiaries`
- creare `apiaries`
- listare `hives` pentru un apiary
- creare `hives`
- ecran de `hive details`

## Cum pornești după ce ai Flutter instalat

1. Instalează pachetele:

```bash
flutter pub get
```

2. Rulează aplicația:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Pe emulator Android, de obicei vei folosi:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

## Următorii pași în mobil

1. Inspection create flow
2. Treatment create flow
3. Varroa reporting
4. Alerts screen
5. Map screen
