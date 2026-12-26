package app

import (
	"github.com/jackc/pgx/v5/pgxpool"
)

type handler struct {
	db *pgxpool.Pool
}

func NewHandler(db *pgxpool.Pool) *handler {
	return &handler{db: db}
}
