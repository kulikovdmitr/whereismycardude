package app

import (
	"context"
	"errors"
	"fmt"
	"whereismycar/gen"
)

func (h *handler) GetListings(ctx context.Context) (gen.GetListingsRes, error) {

	query := `SELECT id FROM listings`

	rows, err := h.db.Query(ctx, query)
	if err != nil {
		return nil, errors.New("ошибка получения списка объявлений")
	}

	defer rows.Close()

	var items []gen.Listing

	for rows.Next() {
		var item gen.Listing

		if err := rows.Scan(&item.ID, &item.Title, &item.Price); err != nil {
			return nil, fmt.Errorf("ошибка чтения строки: %w", err)
		}
		items = append(items, item)
	}

	//если записей нет чтоб не было null
	if items == nil {
		items = make([]gen.Listing, 0)
	}

	res := gen.GetListingsOKApplicationJSON(items)
	return &res, nil

}
