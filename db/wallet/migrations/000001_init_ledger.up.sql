BEGIN;

-- Debit or credit: the two sides of every entry.
CREATE TYPE entry_direction AS ENUM ('debit', 'credit');

-- An account is anything that holds money: a user's wallet, or a
-- system account, like the bank account that deposits come from.
CREATE TABLE accounts (
    id              uuid            PRIMARY KEY DEFAULT gen_random_uuid(),
    -- the user from the auth service; NULL for system accounts
    owner_id        uuid,
    name            text            NOT NULL CHECK (name <> ''),
    currency        text            NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
    normal_balance  entry_direction NOT NULL,
    created_at      timestamptz     NOT NULL DEFAULT now(),
    UNIQUE (id, currency)
);

CREATE INDEX accounts_owner_id_idx ON accounts (owner_id);

-- The journal: one row per movement of money.
CREATE TABLE transactions (
    id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
    description text        NOT NULL,
    created_at  timestamptz NOT NULL DEFAULT now()
);

