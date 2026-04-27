# syntax=docker/dockerfile:1

FROM python:3.12-slim-bookworm

WORKDIR /app

ENV PYTHONUNBUFFERED=1 \
    PROXY_MIXED_PORT=8899 \
    PROXY_DASHBOARD_PORT=8898 \
    PROXY_USAGE_LOG_FILE=/tmp/proxy-local/usage.log

COPY proxy /usr/local/bin/proxy

RUN chmod +x /usr/local/bin/proxy \
    && mkdir -p /tmp/proxy-local

EXPOSE 8899 8898

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python3 -c "import os, socket; sock = socket.create_connection(('127.0.0.1', int(os.environ.get('PROXY_MIXED_PORT', '8899'))), 2); sock.close()"

CMD ["sh", "-c", "exec proxy --bind 0.0.0.0 --mixed-port \"${PROXY_MIXED_PORT}\" --dashboard-bind 0.0.0.0 --dashboard-port \"${PROXY_DASHBOARD_PORT}\" --usage-log-file \"${PROXY_USAGE_LOG_FILE}\""]
