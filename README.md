# ASTEAI Mobile App

Flutter mobile client for ASTEAI.

## Supabase setup

The app reads Supabase configuration from compile-time defines:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

Do **not** put the service role key in the Flutter app. Keep it on your backend only (for example on EC2, in a secure admin service, or in Supabase Edge Functions).

## Run locally

```powershell
flutter run \
  --dart-define=SUPABASE_URL=https://vcxrqnkfuufvyiztunwi.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY_HERE
```

## Project data model

The app expects a `profiles` table with fields such as:

- `id`
- `role`
- `account_status`
- `is_verified`
- `language_code`
- `currency_code`
- `last_route`
- `onboarding_completed`

Those values drive routing, permissions, and workspace access.
