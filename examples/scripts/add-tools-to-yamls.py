#!/usr/bin/env python3
"""
Add tools list to server.yaml files by querying each Docker container.
"""
import subprocess
import json
import yaml
import sys
from pathlib import Path

BASE_DIR = Path("/Users/codyrigney/Development/ext-apps/examples")

SERVERS = [
    "budget-allocator-server",
    "cohort-heatmap-server",
    "customer-segmentation-server",
    "scenario-modeler-server",
    "system-monitor-server",
    "pdf-server",
    "sheet-music-server",
    "video-resource-server",
    "shadertoy-server",
    "threejs-server",
    "map-server",
    "debug-server",
    "wiki-explorer-server",
    "transcript-server",
    "integration-server",
    "qr-server",
    "say-server",
]

def get_tools_from_server(server_name):
    """Query a server for its tools list."""
    try:
        # Some servers need longer timeout (say-server loads ML model)
        timeout = 60 if server_name == "say-server" else 20

        # Create MCP requests - need to initialize first
        init_request = {
            "jsonrpc": "2.0",
            "method": "initialize",
            "id": 1,
            "params": {
                "protocolVersion": "2024-11-05",
                "capabilities": {},
                "clientInfo": {"name": "tool-extractor", "version": "1.0"}
            }
        }
        tools_request = {"jsonrpc": "2.0", "method": "tools/list", "id": 2}

        # Send both requests (newline-separated for stdio)
        requests_json = json.dumps(init_request) + "\n" + json.dumps(tools_request) + "\n"

        # Run docker container with stdio transport
        cmd = [
            "docker", "run", "-i", "--rm",
            f"crigneydocker/{server_name}:latest",
            "--stdio"
        ]

        result = subprocess.run(
            cmd,
            input=requests_json.encode(),
            capture_output=True,
            timeout=timeout
        )

        if result.returncode != 0:
            return None

        # Parse responses (we get two: init response and tools response)
        output = result.stdout.decode()
        responses = [json.loads(line) for line in output.strip().split('\n') if line.strip()]

        # Find the tools/list response (id=2)
        tools_response = None
        for resp in responses:
            if resp.get("id") == 2:
                tools_response = resp
                break

        if not tools_response:
            return None

        tools = tools_response.get("result", {}).get("tools", [])

        # Extract just name, title, description
        simplified_tools = []
        for tool in tools:
            simplified_tools.append({
                "name": tool["name"],
                "title": tool.get("title", tool["name"]),
                "description": tool["description"]
            })

        return simplified_tools

    except Exception as e:
        print(f"  ⚠ Error getting tools from {server_name}: {e}", file=sys.stderr)
        return None

def update_server_yaml(server_name, tools):
    """Update server.yaml with tools list."""
    yaml_file = BASE_DIR / server_name / "server.yaml"

    # Read current YAML
    with open(yaml_file, 'r') as f:
        server_config = yaml.safe_load(f)

    # Add tools
    server_config['tools'] = tools

    # Write back with proper ordering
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

    with open(yaml_file, 'w') as f:
        yaml.dump(ordered, f, default_flow_style=False, sort_keys=False, allow_unicode=True)

def main():
    print("=========================================")
    print("Adding tools list to server.yaml files")
    print("=========================================")
    print()

    success_count = 0
    error_count = 0

    for server in SERVERS:
        print(f"Processing {server}...")

        tools = get_tools_from_server(server)

        if tools is None:
            print(f"  ⚠ Could not get tools from {server}, skipping...")
            error_count += 1
            continue

        if len(tools) == 0:
            print(f"  ⚠ No tools found for {server}, skipping...")
            error_count += 1
            continue

        try:
            update_server_yaml(server, tools)
            print(f"  ✓ Added {len(tools)} tools")
            success_count += 1
        except Exception as e:
            print(f"  ⚠ Error updating YAML: {e}")
            error_count += 1

    print()
    print("=========================================")
    print(f"✓ Updated {success_count} servers, {error_count} errors")
    print("=========================================")

if __name__ == "__main__":
    main()
