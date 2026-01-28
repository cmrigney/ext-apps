FROM python:3.11-slim

WORKDIR /app

# Install system dependencies and uv
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && pip install --no-cache-dir uv \
    && rm -rf /var/lib/apt/lists/*

# Copy server files
COPY server.py mcp-app.html ./
COPY *.png ./

# Pre-install dependencies to cache layers
RUN uv pip install --system --index https://pypi.org/simple \
    "mcp>=1.26.0" \
    "uvicorn>=0.34.0" \
    "starlette>=0.46.0" \
    "pocket-tts>=1.0.1"

# Expose HTTP port
EXPOSE 3000

# Set entrypoint
ENTRYPOINT ["uv", "run", "--index", "https://pypi.org/simple", "server.py"]

# Default to stdio
CMD ["--stdio"]
