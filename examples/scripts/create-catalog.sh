#!/bin/bash
set -e

cd /Users/codyrigney/Development/ext-apps/examples

SERVERS=(
  threejs-server
  budget-allocator-server
  cohort-heatmap-server
  customer-segmentation-server
  scenario-modeler-server
  system-monitor-server
  pdf-server
  sheet-music-server
  video-resource-server
  shadertoy-server
  map-server
  debug-server
  wiki-explorer-server
  transcript-server
  integration-server
  qr-server
  say-server
)

# Build --server flags
SERVER_FLAGS=""
for server in "${SERVERS[@]}"; do
  SERVER_FLAGS="${SERVER_FLAGS} --server file://./${server}/server.yaml"
done

echo "========================================="
echo "Creating MCP Apps Private Catalog"
echo "========================================="
echo ""
echo "Including 17 servers:"
for server in "${SERVERS[@]}"; do
  echo "  - ${server}"
done
echo ""

# Create catalog
echo "Creating catalog..."
docker mcp catalog-next create crigneydocker/mcp-apps-catalog:latest \
  --title "MCP Apps Feature Servers" \
  ${SERVER_FLAGS}

echo ""
echo "========================================="
echo "✓ Catalog created successfully!"
echo "========================================="
