INSERT INTO users (id, username, city) VALUES
  (1001, 'seller_anna', 'Москва'),
  (1002, 'seller_ivan', 'Санкт-Петербург'),
  (2001, 'buyer_oleg',  'Москва')
ON CONFLICT (id) DO NOTHING;

INSERT INTO listings
  (seller_id, brand, model, year, mileage_km, price, city,
   description, vin, status, negotiable)
SELECT v.* FROM (VALUES
  (1001, 'Toyota', 'Camry',  2018,  85000, 1850000, 'Москва',
   'Один владелец, сервисная книжка', 'JTNB11HK103000001', 'active', true),
  (1001, 'BMW',    '3 Series', 2012, 160000, 1100000, 'Москва',
   NULL, 'WBA3A5C50DF123456', 'active', false),
  (1002, 'Lada',   'Vesta',  2020,  60000,  950000, 'Санкт-Петербург',
   'Без торга', 'XTA210990Y2765499', 'active', true),
  -- не active: должно отсеиваться лентой; vin пустой: проверка NULL
  (1002, 'Kia',    'Rio',    2016, 120000,  700000, 'Санкт-Петербург',
   'На модерации', NULL, 'pending', true)
) AS v(seller_id, brand, model, year, mileage_km, price, city,
       description, vin, status, negotiable)
WHERE NOT EXISTS (
  SELECT 1 FROM listings l
  WHERE l.seller_id = v.seller_id AND l.brand = v.brand
    AND l.model = v.model AND l.year = v.year
);

-- три фото каждому объявлению, у которого их ещё нет
INSERT INTO photos (listing_id, tg_file_id, position)
SELECT l.id, 'fake_file_' || l.id || '_' || p, p
FROM listings l
CROSS JOIN generate_series(0, 2) AS p
WHERE NOT EXISTS (SELECT 1 FROM photos ph WHERE ph.listing_id = l.id);