#!/usr/bin/env bash
# Deprecated alias — use sync-ai-config-to-global.sh
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/sync-ai-config-to-global.sh" "$@"
