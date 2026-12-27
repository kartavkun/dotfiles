#!/bin/sh
set -eu

config_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
credentials="$config_dir/.credentials.json"
[ -r "$credentials" ] || exit 1

jq -r '
    .claudeAiOauth.accessToken // empty
    | select(length > 0)
    | "header = \"Authorization: Bearer \(.)\""
' "$credentials" |
    curl --disable --silent --fail --connect-timeout 3 --max-time 8 \
        --config - \
        --header 'anthropic-beta: oauth-2025-04-20' \
        'https://api.anthropic.com/api/oauth/usage'
