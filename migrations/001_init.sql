-- Clube dos Animais — initial schema.
-- Idempotent: safe to run repeatedly (CREATE ... IF NOT EXISTS).

-- gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- --- Catalogs -------------------------------------------------------------

-- Animals you can claim (real animals + codenames). max_capacity NULL = no cap.
CREATE TABLE IF NOT EXISTS animals (
  id           TEXT PRIMARY KEY,
  name         TEXT NOT NULL,
  icon         TEXT,
  max_capacity INTEGER
);

-- "Estados animais" — the debochado mood tags a member carries.
CREATE TABLE IF NOT EXISTS states (
  id         TEXT PRIMARY KEY,
  name       TEXT NOT NULL,
  icon       TEXT NOT NULL,
  sort_order INTEGER NOT NULL
);

-- Reusable phrases a member can carry (users.current_phrase points at one).
CREATE TABLE IF NOT EXISTS phrases (
  id         TEXT PRIMARY KEY,
  text       TEXT NOT NULL,
  sort_order INTEGER NOT NULL
);

-- --- Users ----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS users (
  id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  member_number      INTEGER UNIQUE NOT NULL,
  phone              TEXT UNIQUE,
  real_name          TEXT NOT NULL DEFAULT '',
  has_name           BOOLEAN NOT NULL DEFAULT FALSE,
  animal_id          TEXT NOT NULL REFERENCES animals(id),
  animal_name        TEXT NOT NULL,
  state_id           TEXT NOT NULL REFERENCES states(id),
  current_phrase     TEXT,
  avatar_color_value BIGINT NOT NULL,
  paw_count          INTEGER NOT NULL DEFAULT 0,
  role               TEXT NOT NULL DEFAULT 'member', -- 'founder' | 'member'
  invited_by         UUID REFERENCES users(id),
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- --- Invites --------------------------------------------------------------

CREATE TABLE IF NOT EXISTS invites (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  token           TEXT UNIQUE NOT NULL,
  inviter_id      UUID NOT NULL REFERENCES users(id),
  bet_animal_id   TEXT NOT NULL REFERENCES animals(id),
  bet_animal_name TEXT NOT NULL,
  justification   TEXT NOT NULL,
  status          TEXT NOT NULL DEFAULT 'pending', -- pending | used | expired
  used_by         UUID REFERENCES users(id),
  used_at         TIMESTAMPTZ,
  expires_at      TIMESTAMPTZ NOT NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_invites_inviter ON invites(inviter_id);

-- --- Config (key/value app settings) -------------------------------------

CREATE TABLE IF NOT EXISTS config (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
