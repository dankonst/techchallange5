FROM golang:1.21.13-alpine3.20 AS dependencies

WORKDIR /src

COPY src/go.mod src/go.sum ./

RUN go mod download \
    && go mod verify

FROM dependencies AS validation

COPY src/ ./

RUN go test ./... \
    && go vet ./...

FROM validation AS builder

RUN CGO_ENABLED=0 GOOS=linux go build \
      -trimpath \
      -ldflags="-s -w" \
      -o /out/donation-service \
      .

FROM alpine:3.20.3

RUN apk add --no-cache ca-certificates \
    && addgroup -S -g 10001 solidary \
    && adduser -S -D -H -u 10001 -G solidary solidary

WORKDIR /app

COPY --from=builder --chown=10001:10001 /out/donation-service ./donation-service

USER 10001:10001

EXPOSE 8082

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=5 \
  CMD ["wget", "-q", "-O", "-", "http://127.0.0.1:8082/health"]

ENTRYPOINT ["/app/donation-service"]
