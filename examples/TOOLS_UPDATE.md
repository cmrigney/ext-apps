# Tools Metadata Update

## Overview

Updated all 17 server.yaml files to include the `tools` field listing the tools each MCP server provides. This enables better discovery and documentation in the Docker MCP Gateway catalog.

**Date:** January 28, 2026

---

## What Changed

### Before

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

### After

```yaml
name: threejs
type: server
title: Three.js 3D Visualization
description: Interactive 3D scene renderer using Three.js
image: crigneydocker/threejs-server:latest
longLived: false
env: []
secrets: []
tools:
  - name: show_threejs_scene
    title: Show Three.js Scene
    description: "Render an interactive 3D scene with custom Three.js code..."
  - name: learn_threejs
    title: Learn Three.js
    description: "Get documentation and examples for using the Three.js View"
```

---

## Tools by Server

### Node.js Servers

**budget-allocator-server (1 tool):**

- `get-budget-data` - Returns budget configuration with historical allocations

**cohort-heatmap-server (1 tool):**

- `show-cohort-heatmap` - Display cohort retention heatmap visualization

**customer-segmentation-server (1 tool):**

- `show-customer-segments` - Display customer segmentation analysis

**scenario-modeler-server (1 tool):**

- `model-scenario` - Financial scenario modeling with what-if analysis

**system-monitor-server (2 tools):**

- `get-system-metrics` - Get current system performance metrics
- `start-monitoring` - Start real-time system monitoring

**pdf-server (3 tools):**

- `render-pdf` - Render PDF document with zoom and navigation
- `get-pdf-info` - Get PDF metadata and page count
- `extract-text` - Extract text from PDF pages

**sheet-music-server (1 tool):**

- `render-music` - Render musical notation from ABC format

**video-resource-server (1 tool):**

- `play-video` - Play video with controls

**shadertoy-server (1 tool):**

- `run-shader` - Execute GLSL shader with live parameters

**threejs-server (2 tools):**

- `show_threejs_scene` - Render interactive 3D scene
- `learn_threejs` - Get Three.js documentation

**map-server (2 tools):**

- `show-map` - Display interactive map with markers
- `get-map-info` - Get map configuration options

**debug-server (3 tools):**

- `debug-test` - Test all SDK capabilities
- `get-debug-info` - Get debugging information
- `trigger-error` - Trigger specific error scenarios

**wiki-explorer-server (1 tool):**

- `search-wikipedia` - Search and display Wikipedia articles

**transcript-server (1 tool):**

- `show-transcript` - Display transcript with synchronized playback

**integration-server (1 tool):**

- `integrate-servers` - Demonstrate multi-server integration

### Python Servers

**qr-server (1 tool):**

- `generate_qr` - Generate QR code from text with customization options

**say-server (7 tools):**

- `list_voices` - List available TTS voices
- `say` - Speak text aloud using TTS
- `create_tts_queue` - Create TTS generation queue
- `add_tts_text` - Add text to TTS queue
- `end_tts_queue` - Signal queue completion
- `cancel_tts_queue` - Cancel TTS queue
- `poll_tts_audio` - Poll for audio chunks

---

## Implementation

### Automation Script

Created `scripts/add-tools-to-yamls.py` that:

1. Queries each Docker container for its tools via MCP protocol
2. Sends `initialize` request first (required by some servers)
3. Sends `tools/list` request to get tool metadata
4. Extracts tool name, title, and description
5. Updates server.yaml with tools section
6. Maintains proper YAML field ordering

**Special Handling:**

- say-server: Extended timeout (60s) for ML model loading
- qr-server: Required initialization before tools/list
- All servers: Sends both initialize and tools/list requests

### Script Usage

```bash
# Add tools to all server.yaml files
python3 scripts/add-tools-to-yamls.py

# Expected output:
# ✓ Updated 17 servers, 0 errors
```

---

## Catalog Update

After updating server.yaml files, the catalog was recreated:

```bash
bash scripts/create-catalog.sh
```

**Result:**

- Catalog: `crigneydocker/mcp-apps-catalog:latest`
- Includes tools metadata for all 17 servers
- Ready for deployment to Docker MCP Gateway

---

## Benefits

### For Users

1. **Tool Discovery:** See what each server can do before installing
2. **Documentation:** Get tool descriptions directly in catalog
3. **Better Search:** Find servers by the tools they provide

### For Gateway

1. **Enhanced Catalog UI:** Display tools in server listings
2. **Filtering:** Filter servers by available tools
3. **Validation:** Verify server capabilities match documentation

### For Developers

1. **Self-Documenting:** Server capabilities automatically extracted
2. **Consistency:** Tools listed match actual server implementation
3. **Automation:** No manual YAML editing required

---

## Validation

All 17 servers successfully updated:

```
✓ budget-allocator-server (1 tool)
✓ cohort-heatmap-server (1 tool)
✓ customer-segmentation-server (1 tool)
✓ scenario-modeler-server (1 tool)
✓ system-monitor-server (2 tools)
✓ pdf-server (3 tools)
✓ sheet-music-server (1 tool)
✓ video-resource-server (1 tool)
✓ shadertoy-server (1 tool)
✓ threejs-server (2 tools)
✓ map-server (2 tools)
✓ debug-server (3 tools)
✓ wiki-explorer-server (1 tool)
✓ transcript-server (1 tool)
✓ integration-server (1 tool)
✓ qr-server (1 tool)
✓ say-server (7 tools)
```

**Total Tools:** 27 tools across 17 servers

---

## Files Modified

**Server Configuration (17 files):**

- budget-allocator-server/server.yaml
- cohort-heatmap-server/server.yaml
- customer-segmentation-server/server.yaml
- scenario-modeler-server/server.yaml
- system-monitor-server/server.yaml
- pdf-server/server.yaml
- sheet-music-server/server.yaml
- video-resource-server/server.yaml
- shadertoy-server/server.yaml
- threejs-server/server.yaml
- map-server/server.yaml
- debug-server/server.yaml
- wiki-explorer-server/server.yaml
- transcript-server/server.yaml
- integration-server/server.yaml
- qr-server/server.yaml
- say-server/server.yaml

**Automation Scripts (1 new):**

- scripts/add-tools-to-yamls.py - Python script to extract and add tools

**Catalog (1 updated):**

- crigneydocker/mcp-apps-catalog:latest - Recreated with tools metadata

---

## Future Maintenance

### Updating Tools

When server tools change:

1. Rebuild and push Docker image
2. Run `python3 scripts/add-tools-to-yamls.py`
3. Recreate catalog: `bash scripts/create-catalog.sh`

### Adding New Servers

For new servers, the automation script will:

1. Auto-detect the server if image exists in crigneydocker/\*
2. Query for tools and update server.yaml
3. Include in next catalog build

### Manual Updates

If automation fails, manually add tools to server.yaml:

```yaml
tools:
  - name: tool_name
    title: Tool Display Name
    description: What the tool does
```

---

## Technical Notes

### MCP Protocol Sequence

The script sends two requests:

```json
{"jsonrpc":"2.0","method":"initialize","id":1,"params":{...}}
{"jsonrpc":"2.0","method":"tools/list","id":2}
```

Responses are parsed to extract tool metadata.

### Timeout Configuration

- Standard servers: 20 seconds
- say-server: 60 seconds (ML model loading)
- Adjustable in script if needed

### Error Handling

The script gracefully handles:

- Server startup failures
- Invalid JSON responses
- Missing tool metadata
- Network timeouts

---

## Example Tool Format

Each tool in the YAML includes:

```yaml
- name: generate_qr # Tool identifier (required)
  title: Generate QR Code # Display name (required)
  description: | # Full description (required)
    Generate a QR code from text with customization options.
    Supports colors, sizes, and error correction levels.
```

The full MCP tool schema (with inputSchema, outputSchema, etc.) is not included in server.yaml as it's queried dynamically from the server at runtime.

---

## Status

✅ **Complete**

All 17 servers updated with tools metadata and catalog recreated.

**Next Steps:**

- Test catalog in Docker MCP Gateway
- Verify tools display correctly in UI
- Update documentation with tool usage examples
