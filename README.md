# Suuqsade App (Flutter)

Customer mobile app for the Suuqsade proxy-shopping platform.

## Prerequisites

- Flutter 3.41+
- Running [Suuqsade-API](../Suuqsade-API) backend (`php artisan serve`)

## Run locally

**1. Start the API** (must accept connections from your phone):

```bash
cd ../Suuqsade-API
php artisan serve --host=0.0.0.0 --port=8000
```

**2. Run the app** — pick the URL for your device:

```bash
flutter pub get

# Windows desktop / iOS simulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000

# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Physical Android phone (replace with your PC's Wi‑Fi IP — run `ipconfig` on Windows)
flutter run --dart-define=API_BASE_URL=http://10.162.208.33:8000
```

Phone and PC must be on the **same Wi‑Fi**. If you changed networks, update the IP in the command above.

If the app misbehaves after code changes, do a full rebuild:

```bash
flutter clean
flutter pub get
flutter run --dart-define=API_BASE_URL=http://YOUR_PC_IP:8000
```

## MVP auth

Fixed OTP mode: use code **123456** on the login screen.

## Week 3 scope (this build)

- Phone + OTP login (Sanctum)
- Home: paste Shein/Amazon link, single or batch submit
- My Orders: filters, status pills, batch grouping
- Order detail: timeline, quote breakdown, 20s polling
- Payment: merchant number, USSD copy, mark payment sent
- Notifications list
- Profile: name, address, language
- Trending: coming soon placeholder
- FCM token registration (requires Firebase project — see below)

## Firebase / FCM (optional — post Week 3)

Push notifications are **disabled** until you add Firebase. The app runs without it.

When ready: create a Firebase project, run `flutterfire configure`, re-add `firebase_core` and `firebase_messaging` to `pubspec.yaml`, and restore the real `FcmService` implementation.

## Design reference

UI follows the Figma prototype in `Suuqsade Mobile App Design refrence/` and brand purple `#431475`.

See [CONTEXT.md](./CONTEXT.md) for full product spec.
