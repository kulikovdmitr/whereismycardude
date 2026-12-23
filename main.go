package main

import (
	// "errors"
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"

	"os"
	"whereismycar/app"
	"whereismycar/gen"

	"github.com/BurntSushi/toml"
)

type handler struct{}

func (h *handler) GetPing(ctx context.Context) (*gen.GetPingOK, error) {
	return &gen.GetPingOK{}, nil
}

func main() {

	if err := run(); err != nil {
		log.Fatal(err)
	}

	//запуск сервера
	srv, err := gen.NewServer(&handler{})
	if err != nil {
		log.Fatal(err)
	}

	http.Handle("/", srv)
	log.Fatal(http.ListenAndServe(":8080", nil))
}

func run() error {

	// 1. Задаем дефолтные значения
	// @TODO: перенести все в отдельный cfg-пакет
	cfg := app.Config{
		Title:         "Default Title",
		DSN:           "Default DSN",
		TelegramToken: "Default telegram token",
	}

	// 2. Читаем несекретный конфиг из файла (если он есть)
	if a, err := toml.DecodeFile("app.toml", &cfg); err != nil {
		fmt.Println(a)
		// Игнорируем ошибку, только если файла нет, иначе падаем
		if !errors.Is(err, os.ErrNotExist) {
			return fmt.Errorf("ошибка чтения app.toml: %w", err)
		}
	}

	if _, err := toml.DecodeFile("app.toml", &cfg); err != nil {
		fmt.Println("Ошибка:", err)
		return nil
	}
	// @TODO удалить
	fmt.Printf("Название сервиса: %s\n", cfg.Title)
	fmt.Printf("DSN: %s\n", cfg.DSN)
	fmt.Printf("Telegram token: %s\n", cfg.TelegramToken)

	app.Run(context.Background(), cfg)

	return nil
}
