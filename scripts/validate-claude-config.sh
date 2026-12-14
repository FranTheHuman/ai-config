#!/usr/bin/env bash
# Deprecated alias — use validate-ai-config.sh
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/validate-ai-config.sh" "$@"
