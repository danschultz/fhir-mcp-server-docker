FROM python:3.12-slim

LABEL org.opencontainers.image.source="https://github.com/danschultz/fhir-mcp-server-docker"
LABEL org.opencontainers.image.description="Docker image for the WSO2 FHIR MCP Server"
LABEL org.opencontainers.image.licenses="MIT"

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Override the package default of "localhost" so the server is reachable from outside the container
ENV FHIR_MCP_HOST=0.0.0.0

ARG FHIR_MCP_SERVER_VERSION=0.10.0

RUN pip install --no-cache-dir "fhir-mcp-server==${FHIR_MCP_SERVER_VERSION}"

RUN groupadd --system fhir && useradd --system --gid fhir --no-create-home fhir

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER fhir

EXPOSE 8000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["--transport", "streamable-http", "--log-level", "INFO"]
