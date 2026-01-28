# ============ Build Stage ============
FROM node:22-slim AS builder

WORKDIR /build

# Install bun for build process
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    unzip \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL https://bun.sh/install | bash \
    && ln -s ~/.bun/bin/bun /usr/local/bin/bun \
    && ln -s ~/.bun/bin/bunx /usr/local/bin/bunx \
    && bun --version

# Copy package files for dependency installation
COPY package.json package-lock.json* ./

# Install ALL dependencies (dev + prod needed for build)
RUN npm install --legacy-peer-deps

# Copy source files needed for compilation
COPY tsconfig*.json vite.config.ts ./
COPY main.ts server.ts ./
COPY mcp-app.html ./
COPY src/ ./src/

# Build the project (TypeScript + Vite)
RUN npm run build

# ============ Production Stage ============
FROM node:22-slim

WORKDIR /app

# Copy package.json for production dependencies
COPY package.json ./

# Install ONLY production dependencies
RUN npm install --omit=dev --legacy-peer-deps && npm cache clean --force

# Copy built artifacts from builder stage
COPY --from=builder /build/dist ./dist/

# Expose port for HTTP transport
EXPOSE 3000

# Set entrypoint to run the server
ENTRYPOINT ["node", "dist/index.js"]

# Default to stdio transport
CMD ["--stdio"]
