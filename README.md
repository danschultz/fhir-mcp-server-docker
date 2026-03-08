# fhir-mcp-server Docker

Docker image for the [WSO2 FHIR MCP Server](https://github.com/wso2/fhir-mcp-server), a Model Context Protocol server for querying FHIR-compliant healthcare APIs.

## Pulling the image

```bash
docker pull ghcr.io/danschultz/fhir-mcp-server-docker:latest
```

## Quick start

```bash
docker run --rm \
  -e FHIR_SERVER_BASE_URL=https://hapi.fhir.org/baseR4 \
  -e FHIR_SERVER_DISABLE_AUTHORIZATION=true \
  -p 8000:8000 \
  ghcr.io/danschultz/fhir-mcp-server-docker:latest
```

## Configuration

### Environment variables

All environment variables from the upstream package are supported. The image also sets `FHIR_MCP_HOST=0.0.0.0` by default so the server is reachable from outside the container.

| Variable | Default | Description |
|---|---|---|
| `FHIR_SERVER_BASE_URL` | _(required)_ | Base URL of the FHIR server (e.g. `https://hapi.fhir.org/baseR4`) |
| `FHIR_SERVER_CLIENT_ID` | `""` | OAuth2 client ID |
| `FHIR_SERVER_CLIENT_SECRET` | `""` | OAuth2 client secret |
| `FHIR_SERVER_SCOPES` | `""` | Space-separated OAuth2 scopes |
| `FHIR_SERVER_ACCESS_TOKEN` | _(none)_ | Pre-issued bearer token; bypasses OAuth flow |
| `FHIR_SERVER_DISABLE_AUTHORIZATION` | `false` | Set to `true` for open/public FHIR servers |
| `FHIR_MCP_HOST` | `0.0.0.0` | Host the MCP server binds to |
| `FHIR_MCP_PORT` | `8000` | Port the MCP server listens on |
| `FHIR_MCP_SERVER_URL` | _(none)_ | Override base URL (e.g. when behind a reverse proxy) |
| `FHIR_MCP_REQUEST_TIMEOUT` | `30` | Request timeout in seconds |

### Command-line arguments

The default command passes `--transport streamable-http --log-level INFO`. Override via `CMD`:

```bash
# Use stdio transport
docker run --rm \
  -e FHIR_SERVER_BASE_URL=https://hapi.fhir.org/baseR4 \
  ghcr.io/danschultz/fhir-mcp-server-docker:latest \
  --transport stdio --log-level DEBUG
```

Available transports: `stdio`, `sse`, `streamable-http`
Available log levels: `DEBUG`, `INFO`, `WARN`, `ERROR`

### Docker Secrets

Sensitive variables support the `_FILE` convention for use with [Docker Secrets](https://docs.docker.com/engine/swarm/secrets/). Set the `_FILE` variant to a path and the entrypoint will read the secret value from that file at startup.

Supported `_FILE` variables:
- `FHIR_SERVER_CLIENT_SECRET_FILE`
- `FHIR_SERVER_ACCESS_TOKEN_FILE`

Example with Docker Secrets:

```bash
echo "my-client-secret" | docker secret create fhir_client_secret -

docker service create \
  --secret fhir_client_secret \
  -e FHIR_SERVER_BASE_URL=https://my-fhir-server.example.com/fhir \
  -e FHIR_SERVER_CLIENT_ID=my-client-id \
  -e FHIR_SERVER_CLIENT_SECRET_FILE=/run/secrets/fhir_client_secret \
  ghcr.io/danschultz/fhir-mcp-server-docker:latest
```

Example with Docker Compose secrets:

```yaml
services:
  fhir-mcp:
    image: ghcr.io/danschultz/fhir-mcp-server-docker:latest
    ports:
      - "8000:8000"
    environment:
      FHIR_SERVER_BASE_URL: https://my-fhir-server.example.com/fhir
      FHIR_SERVER_CLIENT_ID: my-client-id
      FHIR_SERVER_CLIENT_SECRET_FILE: /run/secrets/fhir_client_secret
    secrets:
      - fhir_client_secret

secrets:
  fhir_client_secret:
    file: ./secrets/client_secret.txt
```

## Building locally

```bash
docker build -t fhir-mcp-server .

# Pin to a specific upstream version
docker build --build-arg FHIR_MCP_SERVER_VERSION=0.10.0 -t fhir-mcp-server .
```
