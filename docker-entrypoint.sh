#!/bin/bash
set -euo pipefail

# Docker Secrets support: for each sensitive env var, if a corresponding
# _FILE variant is set, read the secret value from that file.
for secret_var in FHIR_SERVER_CLIENT_SECRET FHIR_SERVER_ACCESS_TOKEN; do
    file_var="${secret_var}_FILE"
    file_path="${!file_var:-}"
    if [ -n "$file_path" ]; then
        if [ -f "$file_path" ]; then
            export "${secret_var}=$(< "$file_path")"
        else
            echo "WARNING: ${file_var} is set to '${file_path}' but the file does not exist" >&2
        fi
    fi
done

exec fhir-mcp-server "$@"
