# Arize Phoenix Local Server

This repo runs a local Arize Phoenix server to capture OpenTelemetry (OTLP) telemetry from a local service (your app on port 5055). Phoenix exposes standard OTLP receiver ports so you can point your app's exporter to it.

## What this provides
- Phoenix UI on `http://localhost:6006`
- OTLP HTTP receiver on `http://localhost:4318` (path `/v1/traces`)
- OTLP gRPC receiver on `localhost:4317`
- Persistent workspace at `./workspace`

> Refer to the official docs for details and advanced setup: https://arize.com/docs/phoenix

## Run with Docker or Podman (recommended)

Prereqs: Docker or Podman with the Compose plugin.

```
# Start Phoenix
# Docker
make up
# Podman
make up ENGINE=podman

# Tail logs
make logs

# Stop
# Docker
make down
# Podman
make down ENGINE=podman
```

Once running, open the UI at `http://localhost:6006`.

If you don’t have the Compose plugin for Podman, you can run without Compose:

```
podman build -t phoenix .
podman run -d \
  --name phoenix \
  -p 6006:6006 -p 4317:4317 -p 4318:4318 \
  -v $(pwd)/workspace:/workspace \
  phoenix

# Logs
podman logs -f phoenix

# Stop
podman rm -f phoenix
```

## Run locally without Docker

Prereqs: Python 3.10+.

```
# Set up venv and install Phoenix
make install

# Start Phoenix
make serve
```

## Point your service at Phoenix

Instrument your local service and configure its OTLP exporter to send telemetry to Phoenix. Common environment variables:

```
# Option 1: OTLP over HTTP (recommended for simplicity)
export OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
# Some SDKs require setting traces endpoint explicitly:
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=http://localhost:4318/v1/traces

# Option 2: OTLP over gRPC
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317

# Helpful metadata
export OTEL_SERVICE_NAME=my-local-service
```

If your app runs on `http://localhost:5055`, that port is unrelated to OTLP export. Your app should still export telemetry to Phoenix on ports `4317` (gRPC) or `4318` (HTTP) as shown above.

## Workspace and data

Phoenix data is persisted to `./workspace` by default (mounted into the container). You can remove it safely during development if you want a fresh start:

```
rm -rf workspace
```

## Troubleshooting
- If logs show that Phoenix is running but you don’t see data, verify your app is actually exporting OTLP traces and that the endpoint/port matches `localhost:4318` (HTTP) or `localhost:4317` (gRPC).
- Some SDKs require both `OTEL_EXPORTER_OTLP_ENDPOINT` and the signal-specific env (e.g., `OTEL_EXPORTER_OTLP_TRACES_ENDPOINT`). Prefer the HTTP variant with explicit `/v1/traces` if unsure.
- If a port is in use, adjust the port mapping in `docker-compose.yml` and match the endpoint in your app.

```
# docker-compose.yml (ports section)
ports:
  - "7000:6006"  # UI on 7000
  - "14317:4317" # gRPC
  - "14318:4318" # HTTP
```

Then point the exporter to the new port, e.g., `http://localhost:14318`.

## Notes
- This setup is intentionally minimal and focused on local development.
- For advanced networking, auth, or remote deployments, consult the Phoenix docs.
