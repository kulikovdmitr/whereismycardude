package app

import (
	"context"
	"fmt"
	"whereismycar/gen"
)

func (h *handler) AddListing(ctx context.Context, req *gen.NewListing) (gen.AddListingRes, error) {

	var sellerID *int
	if v, ok := req.SellerID.Get(); ok {
		sellerID = &v
	}

	var description, vin *string
	if v, ok := req.Description.Get(); ok {
		description = &v
	}
	if v, ok := req.Vin.Get(); ok {
		vin = &v
	}

	status := req.Status.Or("active")

	query := `INSERT INTO listings (seller_id, brand, model, year, mileage_km, price, city,
   description, vin, status, negotiable)
   		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
		RETURNING id`

	var id int

	err := h.db.QueryRow(ctx, query,
		sellerID,
		req.Brand,
		req.Model,
		req.Year,
		req.MileageKm,
		req.Price,
		req.City,
		description,
		vin,
		status,
		req.Negotiable,
	).Scan(&id)

	if err != nil {
		return nil, fmt.Errorf("query listings: %w", err)
	}

	return &gen.Listing{
		ID:          id,
		Brand:       req.Brand,
		Model:       req.Model,
		Year:        req.Year,
		MileageKm:   req.MileageKm,
		Title:       req.Title,
		Price:       req.Price,
		City:        req.City,
		Negotiable:  req.Negotiable,
		Photos:      req.Photos,
		Vin:         req.Vin,
		SellerID:    req.SellerID,
		Status:      gen.NewOptString(req.Status.Value),
		Description: req.Description,
	}, nil
}
