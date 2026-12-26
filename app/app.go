package app

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"whereismycar/gen"
)

type Config struct {
	DSN           string
	TelegramToken string
	Title         string
}

func Run(ctx context.Context, cfg Config) error {
	fmt.Print("started")

	pool, err := pgxpool.New(ctx, cfg.DSN)
	if err != nil {
		fmt.Println("Error Pgx New")
		return fmt.Errorf("create pool: %w", err)
	}

	defer pool.Close()

	pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)

	err = pool.Ping(pingCtx)

	cancel()

	if err != nil {
		fmt.Println("Error Pool Ping")
		return fmt.Errorf("ping db: %w", err)
	}

	log.Println("db: connected")

	h := NewHandler(pool)

	//запуск сервера
	srv, err := gen.NewServer(h)
	if err != nil {
		return fmt.Errorf("create server: %w", err)
	}

	http.Handle("/", srv)
	log.Fatal(http.ListenAndServe(":8080", nil))

	return nil
}
