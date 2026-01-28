#!/bin/bash
set -e

REGISTRY="crigneydocker"
BASE_DIR="/Users/codyrigney/Development/ext-apps/examples"

# Feature servers only (basic templates excluded)
NODE_SERVERS=(
  budget-allocator-server
  cohort-heatmap-server
  customer-segmentation-server
  scenario-modeler-server
  system-monitor-server
  pdf-server
  sheet-music-server
  video-resource-server
  shadertoy-server
  threejs-server
  map-server
  debug-server
  wiki-explorer-server
  transcript-server
  integration-server
)

PYTHON_SERVERS=(qr-server say-server)

echo "========================================="
echo "Building 17 MCP App Servers"
echo "========================================="
echo ""

# Build Node.js servers with multi-stage Dockerfile
echo "Building Node.js servers (15 total)..."
for server in "${NODE_SERVERS[@]}"; do
  echo ""
  echo "--- Building ${server} ---"
  cd "${BASE_DIR}/${server}"

  # Multi-stage build (no local build needed)
  docker build -t ${REGISTRY}/${server}:latest -t ${REGISTRY}/${server}:1.0.1 .

  # Push both tags
  docker push ${REGISTRY}/${server}:latest
  docker push ${REGISTRY}/${server}:1.0.1

  echo "✓ ${server} built and pushed"
done

# Build Python servers
echo ""
echo "Building Python servers (2 total)..."
for server in "${PYTHON_SERVERS[@]}"; do
  echo ""
  echo "--- Building ${server} ---"
  cd "${BASE_DIR}/${server}"

  docker build -t ${REGISTRY}/${server}:latest -t ${REGISTRY}/${server}:1.0.0 .

  docker push ${REGISTRY}/${server}:latest
  docker push ${REGISTRY}/${server}:1.0.0

  echo "✓ ${server} built and pushed"
done

echo ""
echo "========================================="
echo "✓ All 17 servers built and pushed successfully!"
echo "========================================="
