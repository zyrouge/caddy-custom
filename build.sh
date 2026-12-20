#!/bin/sh

set -eu

ROOT_DIR="$(dirname "$(realpath "$0")")"

. "$ROOT_DIR/_utils.sh"

get_release_info_key() {
    if ! [ -f "$DIST_DIR/$1" ]; then
        "$ROOT_DIR/release-info.sh"
    fi
    cat "$DIST_DIR/$1"
}

echo "Fetching version..."
if [ -z "${CADDY_VERSION:-}" ]; then
    CADDY_VERSION="$(get_release_info_key version.txt)"
fi

echo "Building binary..."
mkdir -p "$DIST_DIR"
GOOS=linux GOARCH=amd64 go run github.com/caddyserver/xcaddy/cmd/xcaddy@latest build "v$CADDY_VERSION" \
    --with github.com/caddy-dns/cloudflare \
    --output "$DIST_DIR/caddy"
echo "Built binary $DIST_DIR/caddy"
