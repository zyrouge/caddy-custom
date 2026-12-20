#!/bin/sh

set -eu

if [ -z "${ROOT_DIR:-}" ]; then
    exit 67
fi

DIST_DIR="$ROOT_DIR/dist"

GIT_URL="https://github.com/zyrouge/caddy-custom.git"
GIT_REPO="zyrouge/caddy-custom"

CADDY_REPO="caddyserver/caddy"
