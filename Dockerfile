FROM golang:1.27.4-alpine AS builder
WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download


# Копируем весь проект и собираем main.go из корня (.)
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/main .

FROM alpine:latest
WORKDIR /app
COPY --from=builder /bin/main ./main

CMD ["./main"]

# Копируем конфиг и миграции, если приложение читает их с диска при запуске
COPY --from=builder /src/app.toml ./app.toml
COPY --from=builder /src/migrations ./migrations

RUN chmod +x ./main

CMD ["./main"]