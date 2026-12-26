# generate:
# 	go generate

up:
	docker compose up -d app

down: 
	docker compose down

fixtures:
	docker compose exec -T db psql -U postgres -d whereismycar < fixtures/pg/000_test_data.sql

migrate-flush:
	docker compose exec -T db psql -U postgres -d whereismycar < migrations/pg/000_drop_table_manual.sql


.PHONY: lint install-hooks

# Форматирование и статическая проверка всего проекта
lint:
	gofmt -w .
	go vet ./...

install-hooks:
	@printf '#!/bin/sh\n\nUNFORMATTED=$$(gofmt -l .)\nif [ -n "$$UNFORMATTED" ]; then\n  echo "Ошибка: следующие файлы не отформатированы (запустите make lint):"\n  echo "$$UNFORMATTED"\n  exit 1\nfi\n\ngo vet ./...\nif [ $$? -ne 0 ]; then\n  echo "Ошибка: go vet нашел проблемы в коде."\n  exit 1\nfi\n' > .git/hooks/pre-commit
	@chmod +x .git/hooks/pre-commit
	@echo "Git pre-commit хук успешно установлен!"
