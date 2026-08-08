# DeepSeek API Bridge — container image
# Build:  docker build -t deepseek-bridge .
# Run:    docker compose up -d          (see docker-compose.yml)

FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOST=0.0.0.0 \
    PORT=8090

# Playwright needs a few system libs to run Chromium headlessly.
RUN apt-get update && apt-get install -y --no-install-recommends \
        libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 \
        libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 \
        libxrandr2 libgbm1 libasound2 libpango-1.0-0 libcairo2 \
        fonts-liberation ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install -r requirements.txt \
    && python -m playwright install chromium --with-deps

COPY . .

# Session lives on a volume so login survives container restarts.
ENV DEEPSEEK_PROFILE_DIR=/app/session/profile

EXPOSE 8090

ENTRYPOINT ["/app/scripts/docker-entrypoint.sh"]