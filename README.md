# Clube dos Animais — API

Local backend for the Clube dos Animais app. **Dart + [dart_frog]** (routes =
controllers) over a **services → repositories** layering, backed by
**PostgreSQL**. Sessions are JWTs minted on OTP verify.

```
controllers (routes/)  →  services (lib/src/services)  →  repositories (lib/src/repositories)  →  Postgres
```

Everything runs locally. No SMS, no deploy, no deep links (out of scope).

## Requirements

- Dart SDK ≥ 3.5 (Flutter's bundled Dart works)
- Docker + Docker Compose
- The dart_frog CLI: `dart pub global activate dart_frog_cli`

## Quick start

```bash
cd api
cp .env.example .env            # optional; defaults work out of the box
dart pub get

# 1. Postgres (defaults to host port 5544 to avoid clashing with a local 5432)
docker compose up -d

# 2. Schema
dart run scripts/migrate.dart

# 3. Seed — exactly the data the app ships mocked (9 members, catalogs, invites)
dart run scripts/seed.dart

# 4. Run the API (needs a real terminal — dart_frog dev uses TTY input)
dart_frog dev --port 8080
```

The API is now at `http://localhost:8080`.

> **Headless / CI:** `dart_frog dev` needs a TTY. To run without one, build and
> start the production server instead:
> ```bash
> dart_frog build
> PORT=8080 dart build/bin/server.dart
> ```

## Configuration

All config is read from the environment, falling back to a `.env` file, then to
sensible dev defaults. See [`.env.example`](.env.example). Key values:

| Var | Default | Notes |
| --- | --- | --- |
| `POSTGRES_PORT` | `5544` | Host port for the Dockerized Postgres |
| `DEV_OTP` | `000000` | **Dev only.** The single fixed OTP that verifies |
| `JWT_SECRET` | `dev-…` | Change for anything but local dev |
| `JWT_TTL_HOURS` | `720` | Session token lifetime |

### Auth (dev OTP)

OTP delivery is **mocked**. `POST /auth/otp/request` accepts any phone and sends
nothing. `POST /auth/otp/verify` accepts only the fixed `DEV_OTP` code and mints
a JWT for the user owning that phone. This is gated entirely by the `DEV_OTP`
env var and must never ship enabled — see `lib/src/services/auth_service.dart`.

Seeded login phones: founder `#001` is `+5511999990001`; members `#002…#009`
are `+5511999990002 … +5511999990009`. All verify with code `000000`.

## Endpoints

| Method | Path | Auth | Purpose |
| --- | --- | --- | --- |
| POST | `/auth/otp/request` | – | "Send" an OTP (mock) |
| POST | `/auth/otp/verify` | – | Verify dev OTP → `{token, user}` |
| GET | `/animals` | – | Animal catalog |
| GET | `/states` | – | Estado-animal catalog |
| GET | `/phrases` | – | Phrase catalog |
| GET | `/invites/:token` | – | Preview an invite (non-consuming) |
| POST | `/invites/:token/join` | – | Atomically redeem → new member + token |
| POST | `/invites` | ✅ | Generate a single-use invite (quota/role) |
| GET | `/me/invites` | ✅ | Your invites + remaining allowance |
| GET | `/members` | ✅ | Full roster |
| GET | `/me` | ✅ | Current member |
| PATCH | `/me` | ✅ | Update name / animal |
| PUT | `/me/state` | ✅ | Set estado animal |
| PUT | `/me/phrase` | ✅ | Set / clear carried phrase |

Authenticated requests send `Authorization: Bearer <jwt>`.

### Invite logic

- **generate** — founders are unlimited; other members are capped by
  `member_invite_quota` (config, default 5). Creates a single-use token with a
  7-day `expires_at`.
- **preview** — validates status/expiry, never consumes.
- **join** — one transaction: create the user, set `invited_by`, mark the invite
  `used`/`used_by` (guarded so concurrent joins can't double-spend).
- **quota accounting** — generating consumes a slot, accepting keeps it spent,
  expiring returns it.

## Tests

The `InviteService` tests cover the critical logic (quota, single-use, expiry,
atomic join). They run against the local Postgres and clean up after themselves:

```bash
docker compose up -d
dart run scripts/migrate.dart
dart test                       # a seed is NOT required for tests
```

## Pointing the Flutter app at this API

In `app/`:

```bash
flutter run --dart-define=USE_API=true
```

The app defaults to its in-memory mocks; `USE_API=true` swaps every repository
binding to its API impl (see `app/lib/core/di/injection.dart`). Base URL is
resolved per platform (`app/lib/core/network/api_config.dart`):

- Web / iOS simulator / desktop → `http://localhost:8080`
- Android emulator → `http://10.0.2.2:8080`
- Override with `--dart-define=API_BASE_URL=http://host:port`

Because the app has no login gate before the main shell, in API mode it
auto-signs-in as the seeded founder (`#001`) using the dev OTP, so every screen
shows the same data the mock did.

[dart_frog]: https://dartfrog.vgv.dev/
