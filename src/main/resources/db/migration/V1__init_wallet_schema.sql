CREATE TABLE wallets (
   id              BIGSERIAL PRIMARY KEY,
   user_id         VARCHAR(64) NOT NULL UNIQUE,
   currency        VARCHAR(3)  NOT NULL DEFAULT 'INR',
   balance         NUMERIC(19, 4) NOT NULL DEFAULT 0.0000 CHECK (balance >= 0),
   status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
   created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
   updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE transactions (
   id                  BIGSERIAL PRIMARY KEY,
   idempotency_key     VARCHAR(100) NOT NULL UNIQUE,
   source_wallet_id    BIGINT REFERENCES wallets(id),
   target_wallet_id    BIGINT REFERENCES wallets(id),
   amount              NUMERIC(19, 4) NOT NULL CHECK (amount > 0),
   type                VARCHAR(20) NOT NULL,
   status              VARCHAR(20) NOT NULL,
   created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ledger_entries (
   id              BIGSERIAL PRIMARY KEY,
   transaction_id  BIGINT NOT NULL REFERENCES transactions(id),
   wallet_id       BIGINT NOT NULL REFERENCES wallets(id),
   entry_type      VARCHAR(10) NOT NULL CHECK (entry_type IN ('DEBIT', 'CREDIT')),
   amount          NUMERIC(19, 4) NOT NULL CHECK (amount > 0),
   balance_after   NUMERIC(19, 4) NOT NULL,
   created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_ledger_wallet_created ON ledger_entries(wallet_id, created_at DESC);