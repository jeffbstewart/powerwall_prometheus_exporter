# Build a static, stdlib-only binary and ship it alone on scratch:
# no shell, no libc, no third-party code in the trust path.
# Builder tracks the newest Go major: only the two most recent majors
# get security fixes, so this must not linger on an aged-out version.
# golang:1.26.12, pinned by digest, resolved 2026-12-12 for the 2026-12 Go security release, GO-2026-7049/7051/7052 in net/http
FROM golang:1.26.12@sha256:18ca4da30c300da23df0aa5a8e4c2bd2d1bffdebdd157069347b9460a121273a AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /powerwall_prometheus_exporter .

# The gateway serves a self-signed certificate and the client dials it
# with InsecureSkipVerify, so the image needs no ca-certificates.
FROM scratch
COPY --from=build /powerwall_prometheus_exporter /powerwall_prometheus_exporter
ENTRYPOINT ["/powerwall_prometheus_exporter"]
