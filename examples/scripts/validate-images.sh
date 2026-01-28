#!/bin/bash
set -e

REGISTRY="crigneydocker"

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
echo "Validating 17 Docker Images"
echo "========================================="
echo ""

FAILED=0
PASSED=0

# Test function
test_server() {
  local server=$1
  local image="${REGISTRY}/${server}:latest"

  echo -n "Testing ${server}... "

  # Pull image
  if ! docker pull ${image} > /dev/null 2>&1; then
    echo "✗ FAILED (pull failed)"
    return 1
  fi

  # Test stdio transport
  local result=$(echo '{"jsonrpc":"2.0","method":"initialize","id":1,"params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | \
    timeout 10 docker run -i --rm ${image} --stdio 2>/dev/null | head -1)

  if echo "$result" | grep -q '"result"'; then
    echo "✓ PASSED"
    return 0
  else
    echo "✗ FAILED (no valid response)"
    return 1
  fi
}

# Test Node.js servers
echo "Node.js Servers:"
for server in "${NODE_SERVERS[@]}"; do
  if test_server "$server"; then
    ((PASSED++))
  else
    ((FAILED++))
  fi
done

echo ""
echo "Python Servers:"
for server in "${PYTHON_SERVERS[@]}"; do
  if test_server "$server"; then
    ((PASSED++))
  else
    ((FAILED++))
  fi
done

echo ""
echo "========================================="
echo "Results: ${PASSED} passed, ${FAILED} failed"
echo "========================================="

if [ $FAILED -gt 0 ]; then
  exit 1
fi
