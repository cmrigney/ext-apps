#!/bin/bash
set -e

REGISTRY="crigneydocker"
BASE_DIR="/Users/codyrigney/Development/ext-apps/examples"
PARALLEL_JOBS=4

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

# Function to build and push a single server
build_server() {
  local server=$1
  local version=$2
  local type=$3

  echo "[$type] Building ${server}..."
  cd "${BASE_DIR}/${server}"

  if ! docker build -t ${REGISTRY}/${server}:latest -t ${REGISTRY}/${server}:${version} . > /tmp/${server}-build.log 2>&1; then
    echo "✗ ${server} build FAILED - see /tmp/${server}-build.log"
    return 1
  fi

  if ! docker push ${REGISTRY}/${server}:latest >> /tmp/${server}-build.log 2>&1; then
    echo "✗ ${server} push FAILED - see /tmp/${server}-build.log"
    return 1
  fi

  if ! docker push ${REGISTRY}/${server}:${version} >> /tmp/${server}-build.log 2>&1; then
    echo "✗ ${server} push FAILED - see /tmp/${server}-build.log"
    return 1
  fi

  echo "✓ ${server} built and pushed"
  return 0
}

export -f build_server
export REGISTRY
export BASE_DIR

echo "========================================="
echo "Building 17 MCP App Servers (${PARALLEL_JOBS} parallel jobs)"
echo "========================================="
echo ""

# Build Node.js servers in parallel
echo "Building Node.js servers (15 total)..."
printf '%s\n' "${NODE_SERVERS[@]}" | xargs -P ${PARALLEL_JOBS} -I {} bash -c 'build_server {} "1.0.1" "Node.js"'

# Build Python servers in parallel
echo ""
echo "Building Python servers (2 total)..."
printf '%s\n' "${PYTHON_SERVERS[@]}" | xargs -P ${PARALLEL_JOBS} -I {} bash -c 'build_server {} "1.0.0" "Python"'

echo ""
echo "========================================="
echo "✓ All 17 servers built and pushed successfully!"
echo "========================================="
echo ""
echo "Build logs available in /tmp/*-build.log"
