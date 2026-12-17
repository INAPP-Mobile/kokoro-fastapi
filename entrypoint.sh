#!/bin/bash
# Railway wrapper entrypoint for Kokoro-FastAPI.
#
# Upstream auth is API_KEYS, a JSON list of accepted keys. Accept a
# plain API_KEY variable instead and convert it here, unless the
# deployer set API_KEYS directly (that wins). With neither set the
# API stays open and the web player works out of the box.
set -e

if [ -z "${API_KEYS:-}" ] && [ -n "${API_KEY:-}" ]; then
    escaped=$(printf '%s' "$API_KEY" | sed 's/\\/\\\\/g; s/"/\\"/g')
    export API_KEYS="[\"$escaped\"]"
    echo "API_KEY set: API and websocket routes now require this key."
fi

cd /app
exec ./entrypoint.sh
