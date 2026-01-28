#!/bin/bash
set -e

BASE_DIR="/Users/codyrigney/Development/ext-apps/examples"

SERVERS=(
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
  qr-server
  say-server
)

echo "========================================="
echo "Adding tools list to server.yaml files"
echo "========================================="
echo ""

for server in "${SERVERS[@]}"; do
  echo "Processing ${server}..."

  # Get tools list from server
  raw_response=$(echo '{"jsonrpc":"2.0","method":"tools/list","id":1}' | \
    timeout 10 docker run -i --rm crigneydocker/${server}:latest --stdio 2>/dev/null)

  if [ $? -ne 0 ] || [ -z "$raw_response" ]; then
    echo "  ⚠ Could not get response from ${server}, skipping..."
    continue
  fi

  tools_json=$(echo "$raw_response" | \
    python3 -c "import sys, json; data=json.load(sys.stdin); print(json.dumps(data['result']['tools'], indent=2))" 2>/dev/null)

  if [ $? -ne 0 ]; then
    echo "  ⚠ Could not parse tools JSON from ${server}, skipping..."
    continue
  fi

  if [ -z "$tools_json" ] || [ "$tools_json" = "[]" ]; then
    echo "  ⚠ No tools found for ${server}, skipping..."
    continue
  fi

  # Convert tools JSON to YAML format for server.yaml
  tools_yaml=$(echo "$tools_json" | python3 << 'PYTHON'
import sys
import json
import yaml

tools = json.load(sys.stdin)
tools_list = []

for tool in tools:
    tool_entry = {
        'name': tool['name'],
        'title': tool.get('title', tool['name']),
        'description': tool['description']
    }
    tools_list.append(tool_entry)

# Output as YAML without document markers
output = yaml.dump({'tools': tools_list}, default_flow_style=False, sort_keys=False)
# Remove the leading document marker if present
output = output.replace('---\n', '')
print(output)
PYTHON
)

  if [ $? -ne 0 ]; then
    echo "  ⚠ Could not convert tools to YAML for ${server}, skipping..."
    continue
  fi

  # Read current server.yaml
  yaml_file="${BASE_DIR}/${server}/server.yaml"

  # Create updated server.yaml with tools section
  python3 << PYTHON
import yaml

# Read current YAML
with open('${yaml_file}', 'r') as f:
    server_config = yaml.safe_load(f)

# Parse tools
tools_data = yaml.safe_load('''${tools_yaml}''')

# Add tools to config
server_config['tools'] = tools_data['tools']

# Write back with proper ordering
with open('${yaml_file}', 'w') as f:
    # Manual ordering for better readability
    ordered = {}
    ordered['name'] = server_config['name']
    ordered['type'] = server_config['type']
    ordered['title'] = server_config['title']
    ordered['description'] = server_config['description']
    ordered['image'] = server_config['image']
    ordered['longLived'] = server_config.get('longLived', False)
    ordered['env'] = server_config.get('env', [])
    ordered['secrets'] = server_config.get('secrets', [])
    if 'tools' in server_config:
        ordered['tools'] = server_config['tools']

    yaml.dump(ordered, f, default_flow_style=False, sort_keys=False, allow_unicode=True)
PYTHON

  echo "  ✓ Added $(echo "$tools_json" | python3 -c "import sys, json; print(len(json.load(sys.stdin)))") tools"
done

echo ""
echo "========================================="
echo "✓ Tools added to server.yaml files"
echo "========================================="
