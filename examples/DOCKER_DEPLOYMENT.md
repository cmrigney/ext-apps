# MCP Apps Docker Deployment

This document describes the dockerization of 17 MCP App feature servers.

## Overview

All 17 MCP App feature servers have been dockerized and pushed to Docker Hub under the `crigneydocker/*` namespace.

### Dockerized Servers

**Node.js/TypeScript Servers (15):**

1. budget-allocator-server
2. cohort-heatmap-server
3. customer-segmentation-server
4. scenario-modeler-server
5. system-monitor-server
6. pdf-server
7. sheet-music-server
8. video-resource-server
9. shadertoy-server
10. threejs-server
11. map-server
12. debug-server
13. wiki-explorer-server
14. transcript-server
15. integration-server

**Python Servers (2):** 16. qr-server 17. say-server

## Docker Images

All images are available on Docker Hub with two tags:

- `crigneydocker/<server-name>:latest` - Always points to the latest version
- `crigneydocker/<server-name>:<version>` - Specific version (1.0.1 for Node.js, 1.0.0 for Python)

**Example:**

```bash
docker pull crigneydocker/threejs-server:latest
docker pull crigneydocker/threejs-server:1.0.1
```

## Build Architecture

### Node.js Servers - Multi-Stage Build

All Node.js servers use a multi-stage Docker build for optimal image size:

**Build Stage:**

- Base: `node:22-slim`
- Installs ca-certificates, curl, unzip, and bun
- Installs all dependencies (dev + prod)
- Compiles TypeScript and bundles with Vite
- Outputs to `/build/dist/`

**Production Stage:**

- Base: `node:22-slim`
- Installs only production dependencies
- Copies built artifacts from build stage
- Final image size: ~150-250MB (vs ~400MB+ without multi-stage)

### Python Servers

**qr-server:**

- Base: `python:3.11-slim`
- Uses `uv` for dependency management
- Lightweight (~150MB)

**say-server:**

- Base: `python:3.11-slim`
- Pre-installs dependencies (Pocket TTS, MCP SDK)
- Larger image due to ML model (~2GB)
- Marked as `longLived: true` in catalog to avoid cold starts

## Running Servers

### Stdio Transport (Default)

```bash
docker run -i --rm crigneydocker/threejs-server:latest --stdio
```

Send MCP protocol messages via stdin:

```bash
echo '{"jsonrpc":"2.0","method":"initialize","id":1}' | \
  docker run -i --rm crigneydocker/threejs-server:latest --stdio
```

### HTTP Transport

```bash
docker run -d -p 3000:3000 --name my-server crigneydocker/threejs-server:latest
```

MCP endpoint available at `http://localhost:3000/mcp`

## Server Configuration

Each server has a `server.yaml` file for Docker MCP Gateway integration:

```yaml
name: threejs
type: server
title: Three.js 3D Visualization
description: Interactive 3D scene renderer using Three.js
image: crigneydocker/threejs-server:latest

longLived: false
env: []
secrets: []
```

**Special Configuration:**

- `say-server` has `longLived: true` due to ~30s model initialization time

## Private Catalog

A private catalog has been created containing all 17 servers for use with Docker MCP Gateway.

### Creating the Catalog

```bash
cd /Users/codyrigney/Development/ext-apps/examples
bash scripts/create-catalog.sh
```

### Using the Catalog

Once the catalog is created, servers can be installed using:

```bash
docker mcp mcp-add <server-name>
```

Example:

```bash
docker mcp mcp-add threejs
docker mcp mcp-add budget-allocator
docker mcp mcp-add say
```

## Automation Scripts

All automation scripts are located in `scripts/`:

### Build Scripts

**`build-all-servers.sh`** - Serial build (90-110 minutes)

```bash
bash scripts/build-all-servers.sh
```

**`build-all-servers-parallel.sh`** - Parallel build with 4 jobs (30-40 minutes)

```bash
bash scripts/build-all-servers-parallel.sh
```

### Configuration Scripts

**`generate-server-yamls.sh`** - Generate server.yaml for all 16 servers (threejs already exists)

```bash
bash scripts/generate-server-yamls.sh
```

**`create-catalog.sh`** - Create private catalog from server.yaml files

```bash
bash scripts/create-catalog.sh
```

### Validation Scripts

**`validate-images.sh`** - Test all 17 images with stdio transport

```bash
bash scripts/validate-images.sh
```

## File Structure

```
examples/
├── scripts/
│   ├── Dockerfile.node.template      # Multi-stage Dockerfile template
│   ├── dockerignore.template         # .dockerignore template
│   ├── build-all-servers.sh          # Serial build script
│   ├── build-all-servers-parallel.sh # Parallel build script
│   ├── generate-server-yamls.sh      # YAML generation script
│   ├── create-catalog.sh             # Catalog creation script
│   ├── validate-images.sh            # Image validation script
│   └── deploy-dockerfiles.sh         # Deploy templates to servers
├── <server-name>/
│   ├── Dockerfile                    # Multi-stage Dockerfile
│   ├── .dockerignore                 # Build exclusions
│   ├── server.yaml                   # MCP Gateway config
│   └── ... (source files)
```

## Rebuilding a Server

To rebuild a single server:

```bash
cd <server-directory>
docker build -t crigneydocker/<server-name>:latest -t crigneydocker/<server-name>:<version> .
docker push crigneydocker/<server-name>:latest
docker push crigneydocker/<server-name>:<version>
```

## Troubleshooting

### Build Failures

Check build logs:

```bash
docker build --no-cache -t test:latest . 2>&1 | tee build.log
```

Common issues:

- Missing ca-certificates (bun install fails)
- Missing bun symlinks (build fails at npm run build)
- Network timeouts during npm install

### Runtime Failures

Test stdio transport:

```bash
echo '{"jsonrpc":"2.0","method":"initialize","id":1,"params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | \
  docker run -i --rm crigneydocker/<server-name>:latest --stdio
```

Expected response should include `"result"` with server capabilities.

### Image Size Issues

Multi-stage builds significantly reduce image size:

- Without multi-stage: ~400-600MB
- With multi-stage: ~150-250MB

Python servers with ML models (say-server) will be larger (~2GB).

## Storage Requirements

**Total storage for all 17 images:** ~15GB

- 15 Node.js servers: ~200MB each = ~3GB
- qr-server: ~150MB
- say-server: ~2GB
- Docker layer cache: ~10GB during builds

## Performance Notes

### Build Times

**Serial builds:** 90-110 minutes total

- Light servers (debug, system-monitor): ~4-5 min
- Medium servers (budget-allocator, threejs): ~6-7 min
- Heavy servers (pdf, map): ~8-10 min
- say-server (Python + ML): ~15-20 min

**Parallel builds (4 jobs):** 30-40 minutes total

### Runtime Performance

- Node.js servers: <1s cold start
- qr-server: <1s cold start
- say-server: ~30s cold start (model loading)
  - Use `longLived: true` in catalog to keep warm

## Version Management

All servers use semantic versioning:

- Node.js servers: `1.0.1` (from package.json)
- Python servers: `1.0.0` (from package.json)

To update versions:

1. Update version in package.json
2. Rebuild with new version tag
3. Update server.yaml if using specific version
4. Recreate catalog

## Security Notes

- All images run as root (Docker default)
- No secrets or credentials baked into images
- Images are public on Docker Hub
- Production deployments should use private registry
- Consider using Docker secrets for sensitive configuration
