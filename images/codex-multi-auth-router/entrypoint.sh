#!/bin/sh
set -eu

export CODEX_HOME="${CODEX_HOME:-/codex-home}"
ROUTER_PORT="${ROUTER_PORT:-44653}"
PUBLIC_PORT="${PUBLIC_PORT:-45678}"
CMA_TOKEN="${CMA_TOKEN:-change-me}"

mkdir -p "$CODEX_HOME/multi-auth"

cat > /tmp/state.json <<JSON
{
  "host": "127.0.0.1",
  "port": ${ROUTER_PORT},
  "clientApiKey": "${CMA_TOKEN}",
  "statePath": "/tmp/state.json",
  "statusPath": "/tmp/status.json",
  "routerScriptPath": "/usr/local/lib/node_modules/codex-multi-auth/scripts/codex-app-router.js",
  "logPath": "/tmp/router.log",
  "identityToken": "k8s"
}
JSON

echo "$(date '+%F %T') starting rotation proxy on 127.0.0.1:${ROUTER_PORT}, socat on 0.0.0.0:${PUBLIC_PORT}"

node /usr/local/lib/node_modules/codex-multi-auth/scripts/codex-app-router.js \
  --state /tmp/state.json \
  --status /tmp/status.json \
  --identity-token k8s &

socat TCP-LISTEN:${PUBLIC_PORT},reuseaddr,fork,bind=0.0.0.0 TCP:127.0.0.1:${ROUTER_PORT} &

wait
