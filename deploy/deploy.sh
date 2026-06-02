#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")"
repo_root=$(CDPATH= cd -- .. && pwd)

env_file="$repo_root/.env"
env_example="$repo_root/.env.example"

if [ ! -f "$env_file" ]; then
    cp "$env_example" "$env_file"
    echo "Created $env_file from .env.example"
else
    echo "Found existing $env_file"
fi

mkdir -p "$repo_root/nginx/certs" "$repo_root/nginx/conf.d"

if docker network inspect edge-net >/dev/null 2>&1; then
    echo "Found Docker network edge-net"
else
    docker network create edge-net >/dev/null
    echo "Created Docker network edge-net"
fi

cert_status="missing"
if [ -f "$repo_root/nginx/certs/tls.crt" ] && [ -f "$repo_root/nginx/certs/tls.key" ]; then
    cert_status="present"
fi

route_count=$(find "$repo_root/nginx/conf.d" -maxdepth 1 -type f -name '*.conf' | wc -l | tr -d ' ')

cat <<EOF
root-proxy setup complete.

Container status: not started
.env: $env_file
TLS files: $cert_status
Route files: $route_count

Next steps:
1. Confirm TLS files exist in nginx/certs/.
2. Confirm route files exist in nginx/conf.d/.
3. Start root-proxy with the Start command in deploy/README.md.
EOF
