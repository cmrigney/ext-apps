# Quick Start Guide - MCP Apps Docker Deployment

## Using Individual Servers

### Pull and Run a Server

```bash
# Pull the image
docker pull crigneydocker/threejs-server:latest

# Run with stdio transport (default)
echo '{"jsonrpc":"2.0","method":"initialize","id":1}' | \
  docker run -i --rm crigneydocker/threejs-server:latest --stdio

# Run with HTTP transport
docker run -d -p 3000:3000 --name threejs crigneydocker/threejs-server:latest
curl -X POST http://localhost:3000/mcp -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"initialize","id":1}'
```

### Available Servers

All servers follow the pattern: `crigneydocker/<server-name>:latest`

**Node.js Servers:**

- budget-allocator-server
- cohort-heatmap-server
- customer-segmentation-server
- scenario-modeler-server
- system-monitor-server
- pdf-server
- sheet-music-server
- video-resource-server
- shadertoy-server
- threejs-server
- map-server
- debug-server
- wiki-explorer-server
- transcript-server
- integration-server

**Python Servers:**

- qr-server
- say-server

## Using the Catalog

### Load the Catalog

```bash
# Add catalog to Docker MCP Gateway
docker mcp catalog-next add crigneydocker/mcp-apps-catalog:latest
```

### Install Servers from Catalog

```bash
# Install by short name (from server.yaml)
docker mcp mcp-add threejs
docker mcp mcp-add budget-allocator
docker mcp mcp-add qr
docker mcp mcp-add say

# List installed servers
docker mcp mcp-list

# Remove a server
docker mcp mcp-remove threejs
```

### Server Names in Catalog

| Server Directory             | Catalog Name          |
| ---------------------------- | --------------------- |
| budget-allocator-server      | budget-allocator      |
| cohort-heatmap-server        | cohort-heatmap        |
| customer-segmentation-server | customer-segmentation |
| scenario-modeler-server      | scenario-modeler      |
| system-monitor-server        | system-monitor        |
| pdf-server                   | pdf                   |
| sheet-music-server           | sheet-music           |
| video-resource-server        | video-resource        |
| shadertoy-server             | shadertoy             |
| threejs-server               | threejs               |
| map-server                   | map                   |
| debug-server                 | debug                 |
| wiki-explorer-server         | wiki-explorer         |
| transcript-server            | transcript            |
| integration-server           | integration           |
| qr-server                    | qr                    |
| say-server                   | say                   |

## Common Commands

### Rebuild a Server

```bash
cd /path/to/server-directory
docker build -t crigneydocker/<server-name>:latest .
docker push crigneydocker/<server-name>:latest
```

### Test a Server

```bash
# Quick test with validation script
bash scripts/validate-images.sh

# Manual test
echo '{"jsonrpc":"2.0","method":"initialize","id":1,"params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | \
  docker run -i --rm crigneydocker/<server-name>:latest --stdio
```

### View Server Logs

```bash
# For HTTP mode
docker logs <container-name>

# For stdio mode (interactive)
docker run -it --rm crigneydocker/<server-name>:latest --stdio
```

## Build Scripts

### Build All Servers (Parallel)

```bash
cd /Users/codyrigney/Development/ext-apps/examples
bash scripts/build-all-servers-parallel.sh
```

### Build All Servers (Serial)

```bash
bash scripts/build-all-servers.sh
```

### Regenerate server.yaml Files

```bash
bash scripts/generate-server-yamls.sh
```

### Recreate Catalog

```bash
bash scripts/create-catalog.sh
```

### Validate All Images

```bash
bash scripts/validate-images.sh
```

## Troubleshooting

### Server Won't Start

1. Check if the image exists:

   ```bash
   docker images | grep crigneydocker/<server-name>
   ```

2. Try pulling the latest:

   ```bash
   docker pull crigneydocker/<server-name>:latest
   ```

3. Check server logs:
   ```bash
   docker logs <container-name>
   ```

### Stdio Not Responding

- Ensure you're running in interactive mode: `docker run -i ...`
- Check JSON formatting of your MCP requests
- Try the validation script to ensure the server is working

### HTTP Endpoint Not Accessible

1. Check if container is running:

   ```bash
   docker ps | grep <server-name>
   ```

2. Check port mapping:

   ```bash
   docker port <container-name>
   ```

3. Test with curl:
   ```bash
   curl http://localhost:3000/mcp
   ```

### Build Failures

1. Clear Docker build cache:

   ```bash
   docker builder prune
   ```

2. Rebuild without cache:

   ```bash
   docker build --no-cache -t crigneydocker/<server-name>:latest .
   ```

3. Check logs in `/tmp/<server-name>-build.log` (for parallel builds)

## Server-Specific Notes

### say-server

- Large image (~2GB) due to Pocket TTS model
- Long cold start (~30s for model loading)
- Marked as `longLived: true` in catalog to stay warm
- First request will be slow, subsequent requests are fast

### integration-server

- Demonstrates integration between multiple MCP servers
- Requires cross-env dependency (now included)
- Uses React for UI components

### pdf-server

- Heavy build due to PDF rendering dependencies
- Image size ~300-400MB
- Supports zoom and navigation controls

### map-server

- Uses Leaflet.js for interactive maps
- Image size ~250-300MB
- Supports multiple map layers

## Advanced Usage

### Override Entrypoint

```bash
# Use bash instead of running server
docker run -it --rm --entrypoint bash crigneydocker/<server-name>:latest

# Run custom command
docker run --rm --entrypoint node crigneydocker/<server-name>:latest dist/index.js --help
```

### Mount Local Files

```bash
# Mount local directory
docker run -v $(pwd)/data:/app/data crigneydocker/<server-name>:latest

# Mount config file
docker run -v $(pwd)/config.json:/app/config.json crigneydocker/<server-name>:latest
```

### Set Environment Variables

```bash
# Set single variable
docker run -e PORT=3001 crigneydocker/<server-name>:latest

# Set from file
docker run --env-file .env crigneydocker/<server-name>:latest
```

### Network Configuration

```bash
# Create custom network
docker network create mcp-network

# Run server on custom network
docker run --network mcp-network --name server1 crigneydocker/<server-name>:latest

# Connect multiple servers
docker run --network mcp-network --name server2 crigneydocker/another-server:latest
```

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Build and Push MCP Server

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Login to Docker Hub
        uses: docker/login-action@v1
        with:
          username: ${{ secrets.DOCKER_USERNAME }}
          password: ${{ secrets.DOCKER_PASSWORD }}

      - name: Build and Push
        run: |
          cd examples/threejs-server
          docker build -t crigneydocker/threejs-server:latest .
          docker push crigneydocker/threejs-server:latest
```

## Support

For issues or questions:

1. Check the documentation in `DOCKER_DEPLOYMENT.md`
2. Review logs in `/tmp/*-build.log` (for parallel builds)
3. Run validation: `bash scripts/validate-images.sh`
4. Check Docker Hub: https://hub.docker.com/u/crigneydocker

## Links

- **Docker Hub:** https://hub.docker.com/u/crigneydocker
- **MCP Apps SDK:** https://github.com/modelcontextprotocol/ext-apps
- **Docker MCP Gateway:** https://docs.docker.com/mcp/
