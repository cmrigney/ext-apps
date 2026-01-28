#!/bin/bash
set -e

BASE_DIR="/Users/codyrigney/Development/ext-apps/examples"

# Function to create server.yaml
create_yaml() {
  local server=$1
  local name=$2
  local title=$3
  local description=$4
  local long_lived=${5:-false}

  cat > "${BASE_DIR}/${server}/server.yaml" <<EOF
name: ${name}
type: server
title: ${title}
description: ${description}
image: crigneydocker/${server}:latest

longLived: ${long_lived}
env: []
secrets: []
EOF

  echo "✓ Generated ${server}/server.yaml"
}

echo "Generating server.yaml files for 16 servers..."
echo ""

# Create YAML for each server
create_yaml "budget-allocator-server" "budget-allocator" "Budget Allocator" "Budget allocator MCP App Server with interactive visualization"
create_yaml "cohort-heatmap-server" "cohort-heatmap" "Cohort Heatmap" "User cohort analysis with interactive heatmap visualization"
create_yaml "customer-segmentation-server" "customer-segmentation" "Customer Segmentation" "Customer segmentation analysis with interactive charts"
create_yaml "scenario-modeler-server" "scenario-modeler" "Scenario Modeler" "Financial scenario modeling with interactive charts and what-if analysis"
create_yaml "system-monitor-server" "system-monitor" "System Monitor" "Real-time system monitoring with live performance metrics"
create_yaml "pdf-server" "pdf" "PDF Viewer" "PDF document viewer and renderer with zoom and navigation controls"
create_yaml "sheet-music-server" "sheet-music" "Sheet Music" "Musical notation renderer using ABC notation format"
create_yaml "video-resource-server" "video-resource" "Video Player" "Video playback with controls for local and streaming media"
create_yaml "shadertoy-server" "shadertoy" "ShaderToy" "GLSL shader renderer with live coding and interactive parameters"
create_yaml "map-server" "map" "Interactive Map" "Geographic data visualization with Leaflet.js and multiple map layers"
create_yaml "debug-server" "debug" "Debug Tools" "Debug MCP App Server for testing all SDK capabilities"
create_yaml "wiki-explorer-server" "wiki-explorer" "Wiki Explorer" "Wikipedia article explorer with search and navigation"
create_yaml "transcript-server" "transcript" "Transcript Viewer" "Audio/video transcript viewer with synchronized playback"
create_yaml "integration-server" "integration" "Integration Demo" "Demonstrates integration between multiple MCP servers"
create_yaml "qr-server" "qr" "QR Code Generator" "Generates QR codes from text input with customizable size and colors"
create_yaml "say-server" "say" "Text-to-Speech" "Streaming TTS with Pocket TTS and karaoke-style text highlighting" "true"

echo ""
echo "✓ Skipping threejs-server (already has server.yaml)"
echo ""
echo "========================================="
echo "✓ Generated 16 server.yaml files"
echo "========================================"
