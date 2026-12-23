CREATE TABLE users (
    id          BIGINT PRIMARY KEY,              -- telegram user id
    username    TEXT,
    city        TEXT,
    is_banned   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
 
CREATE TABLE listings (
    id           BIGSERIAL PRIMARY KEY,
    seller_id    BIGINT NOT NULL REFERENCES users(id),
    brand        TEXT NOT NULL,
    model        TEXT NOT NULL,
    year         SMALLINT NOT NULL CHECK (year BETWEEN 1950 AND 2100),
    mileage_km   INT NOT NULL CHECK (mileage_km >= 0),
    price        INT NOT NULL CHECK (price > 0),
    city         TEXT NOT NULL,
    description  TEXT,
    status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','active','hidden','sold')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    confirmed_at TIMESTAMPTZ NOT NULL DEFAULT now()   -- last "still relevant?" answer
);
CREATE INDEX idx_listings_feed ON listings (city, status, confirmed_at DESC);
 
CREATE TABLE photos (
    id          BIGSERIAL PRIMARY KEY,
    listing_id  BIGINT NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    tg_file_id  TEXT NOT NULL,
    position    SMALLINT NOT NULL DEFAULT 0
);
CREATE INDEX idx_photos_listing ON photos (listing_id, position);
 
CREATE TABLE swipes (
    user_id     BIGINT NOT NULL REFERENCES users(id),
    listing_id  BIGINT NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    action      TEXT NOT NULL CHECK (action IN ('like','skip')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, listing_id)
);
 
CREATE TABLE matches (
    id          BIGSERIAL PRIMARY KEY,
    listing_id  BIGINT NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    buyer_id    BIGINT NOT NULL REFERENCES users(id),
    status      TEXT NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending','accepted','declined')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (listing_id, buyer_id)
);
 
CREATE TABLE reports (
    id          BIGSERIAL PRIMARY KEY,
    listing_id  BIGINT NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    reporter_id BIGINT NOT NULL REFERENCES users(id),
    reason      TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (listing_id, reporter_id)
);

ALTER TABLE matches  ADD COLUMN agreed_price INT;
ALTER TABLE listings ADD COLUMN negotiable BOOLEAN NOT NULL DEFAULT TRUE;