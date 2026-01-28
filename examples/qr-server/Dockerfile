FROM python:3.11-slim

WORKDIR /app

# Install uv
RUN pip install --no-cache-dir uv

# Copy server files
COPY server.py ./
COPY *.html *.png ./

# Expose HTTP port
EXPOSE 3000

# Set entrypoint
ENTRYPOINT ["uv", "run", "--index", "https://pypi.org/simple", "server.py"]

# Default to stdio
CMD ["--stdio"]
