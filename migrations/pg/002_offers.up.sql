CREATE TABLE offers (
    id         BIGSERIAL PRIMARY KEY,
    match_id   BIGINT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
    from_side  TEXT NOT NULL CHECK (from_side IN ('buyer','seller')),
    amount     INT NOT NULL CHECK (amount > 0),
    status     TEXT NOT NULL DEFAULT 'pending'
               CHECK (status IN ('pending','accepted','declined','countered','expired')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX one_pending_offer ON offers (match_id) WHERE status = 'pending';