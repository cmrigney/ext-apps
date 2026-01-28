#!/bin/bash
set -e

BASE_DIR="/Users/codyrigney/Development/ext-apps/examples"
TEMPLATE_DIR="${BASE_DIR}/scripts"

# Node.js feature servers (excluding threejs which we'll update separately)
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
  map-server
  debug-server
  wiki-explorer-server
  transcript-server
  integration-server
)

echo "Deploying Dockerfiles and .dockerignore to 14 Node.js servers..."

for server in "${NODE_SERVERS[@]}"; do
  echo "  → ${server}"
  cp "${TEMPLATE_DIR}/Dockerfile.node.template" "${BASE_DIR}/${server}/Dockerfile"
  cp "${TEMPLATE_DIR}/dockerignore.template" "${BASE_DIR}/${server}/.dockerignore"
done

echo "✓ Deployed Dockerfiles to 14 servers"
echo ""
echo "Now updating threejs-server with multi-stage build..."
