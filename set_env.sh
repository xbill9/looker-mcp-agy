#!/bin/bash

# Check if gcloud is authenticated
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q "@"; then
    echo "Warning: No active gcloud account found."
    echo "Please run 'gcloud auth login' if Google Cloud commands are needed."
fi

# Looker Config
LOOKER_BASE_URL=$(cat "$HOME/looker_url.txt" 2>/dev/null)
LOOKER_CLIENT_ID=$(cat "$HOME/looker_id.txt" 2>/dev/null)
LOOKER_CLIENT_SECRET=$(cat "$HOME/looker_secret.txt" 2>/dev/null)

# Fallback to .env values if files are missing but .env exists
if [ -f .env ]; then
    source .env
fi

# Write .env file
cat <<EOF > .env
GOOGLE_GENAI_USE_VERTEXAI=True
GOOGLE_CLOUD_PROJECT=$PROJECT_ID
GOOGLE_CLOUD_LOCATION=us-central1
GENAI_MODEL="gemini-2.5-flash"
LOOKER_BASE_URL=$LOOKER_BASE_URL
LOOKER_CLIENT_ID=$LOOKER_CLIENT_ID
LOOKER_CLIENT_SECRET=$LOOKER_CLIENT_SECRET
EOF

# Reload environment
source .env

# Write .agents/mcp_config.json with expanded variables
mkdir -p .agents
cat <<EOF > .agents/mcp_config.json
{
  "mcpServers": {
    "looker-toolbox": {
      "command": "/home/xbill/looker-mcp-agy/toolbox",
      "args": ["--stdio", "--prebuilt", "looker,looker-dev"],
      "env": {
        "LOOKER_BASE_URL": "$LOOKER_BASE_URL",
        "LOOKER_CLIENT_ID": "$LOOKER_CLIENT_ID",
        "LOOKER_CLIENT_SECRET": "$LOOKER_CLIENT_SECRET",
        "LOOKER_VERIFY_SSL": "true"
      }
    }
  }
}
EOF

echo "Environment successfully set up and .agents/mcp_config.json has been populated with current Looker credentials!"
echo "Current Environment (.env):"
cat .env
