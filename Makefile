#$(DOCKER)=docker compose
up:
	docker compose up -d app

down: 
	docker compose down

migrate-flush:
	docker compose exec -T db psql -U postgres -d whereismycar < migrations/pg/000_drop_table_manual.sql