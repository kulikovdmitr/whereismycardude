package app

import (
	"context"
	"fmt"
	"strconv"
	"whereismycar/gen"
)

func (h *handler) GetListings(ctx context.Context) (gen.GetListingsRes, error) {

	rows, err := h.db.Query(ctx,
		`SELECT id, brand, model, year, mileage_km, price, city
		FROM listings
		WHERE status = 'active'
		ORDER BY confirmed_at DESC
		LIMIT 50`)
	if err != nil {
		return nil, fmt.Errorf("query listings: %w", err)
	}

	defer rows.Close()

	var items []gen.Listing

	for rows.Next() {

		var (
			item gen.Listing
			id int64
			price int
		)


		 if err := rows.Scan(&id, &item.Brand, &item.Model, &item.Year, &item.MileageKm, &price, &item.City); err != nil {
			return nil, fmt.Errorf("ошибка чтения строки: %w", err)
		}

		item.ID = strconv.FormatInt(id, 10)
		item.Price = float64(price)
		item.Photos = []string{} //заглушка
		items = append(items, item)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("iterate listings: %w", err)
	}

	//если записей нет чтоб не было null
	if items == nil {
		items = make([]gen.Listing, 0)
	}

	res := gen.GetListingsOKApplicationJSON(items)
	return &res, nil

}
