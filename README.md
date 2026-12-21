# Aqar Manager

Construction and finishing management: properties, stages, tasks, expenses and owner follow-up, with four roles (owner, supervisor, specialist, property owner) and three languages (ar / en / fr).

> Personal portfolio project by **Ramy Khashan**.

## What's inside

| Part | Folder | Stack |
|---|---|---|
| Mobile app | `mobile_flutter/` | Flutter · Supabase · Firebase (FCM, Remote Config) |
| Web dashboard | `admin_angular/` | Angular 22.3.4 · supabase-js |
| Backend | Supabase (inside `mobile_flutter/supabase/`) | Postgres · Row Level Security · RPCs · Edge Functions |

There is no separate NestJS server: the apps talk to Supabase directly and Row Level Security protects the data. `backend_nestjs/` is unused.

## Architecture

```mermaid
flowchart LR
  A[Flutter app] -->|supabase-js / RLS| S[(Supabase Postgres)]
  W[Angular dashboard] -->|supabase-js / RLS| S
  S --> F[Edge functions: notify-push, check-deadlines]
  F --> P[FCM push]
```

## Web dashboard

```bash
cd admin_angular
npm install
# put your Supabase URL and anon key in src/environments/environment.ts
npm start
```

Sign in with an existing app account. Tables: properties, stages, tasks, expenses, follow-up notes. What each user sees is decided by the same RLS policies as the mobile app.

## Roadmap

- [x] Mobile app (existing)
- [x] Web dashboard: sign-in, overview, CRUD for properties, stages, tasks, expenses, notes
- [ ] Budget vs actual charts per property and stage
- [ ] Expense receipts gallery (Supabase Storage)
- [ ] Arabic labels in the dashboard
- [ ] Deploy the dashboard and link it here

## Before publishing on GitHub

- `mobile/android/key.properties` and keystores must stay out of git (already in `.gitignore`).
- The Supabase **anon** key is fine in the app. Never commit the **service_role** key.
