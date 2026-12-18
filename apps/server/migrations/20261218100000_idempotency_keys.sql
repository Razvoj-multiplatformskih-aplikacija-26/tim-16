-- migrate:up
-- Server pamti odgovor na svaki zahtev koji je stigao sa Idempotency-Key,
-- da bi ponovljen zahtev (posle prekida veze) dobio isti odgovor bez novog efekta.
-- Ključ važi po korisniku: dva korisnika mogu slučajno da pošalju isti ključ.
CREATE TABLE idempotency_keys (
  user_id text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  key text NOT NULL CHECK (char_length(key) BETWEEN 1 AND 255),
  -- Otisak (SHA-256) metode, putanje i tela: isti ključ sa drugim zahtevom se odbija.
  fingerprint text NOT NULL,
  -- NULL dok se prvi zahtev još obrađuje.
  status int,
  media_type text,
  body text,
  created_at timestamptz NOT NULL,
  PRIMARY KEY (user_id, key)
);

CREATE INDEX idempotency_keys_by_age ON idempotency_keys (created_at);

-- migrate:down
DROP TABLE idempotency_keys;