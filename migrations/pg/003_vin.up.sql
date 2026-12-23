ALTER TABLE listings ADD COLUMN vin TEXT;
CREATE UNIQUE INDEX uniq_listings_vin ON listings (vin)
    WHERE vin IS NOT NULL AND status IN ('pending','active');