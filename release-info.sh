#!/bin/sh

set -eu

ROOT_DIR="$(dirname "$(realpath "$0")")"

. "$ROOT_DIR/_utils.sh"

mkdir -p "$DIST_DIR"

if [ -z "${CADDY_VERSION:-}" ]; then
    CADDY_VERSION="$(gh api "repos/$CADDY_REPO/releases/latest" --jq .tag_name)"
fi
CADDY_VERSION="${CADDY_VERSION#v}"

if [ -z "$CADDY_VERSION" ]; then
    echo "Error: Failed to fetch caddy version"
    exit 1
fi

echo "Version: $CADDY_VERSION"
echo "$CADDY_VERSION" > "$DIST_DIR/version.txt"

if [ "${FORCE_RELEASE:-}" = "true" ]; then
    NEEDS_RELEASE="true"
fi

if [ -z "${NEEDS_RELEASE:-}" ]; then
    set +e
    RELEASE_INFO=$(gh release view "$CADDY_VERSION" --repo "$GIT_REPO" 2>&1)
    FOUND_VERSION_EXIT_CODE="$?"
    set -e
    if [ "$FOUND_VERSION_EXIT_CODE" -eq 0 ]; then
        NEEDS_RELEASE="false"
    elif printf '%s' "$RELEASE_INFO" | grep -q "release not found"; then
        NEEDS_RELEASE="true"
    else
        echo "Release check: $RELEASE_INFO"
        echo "Error: Failed to fetch release"
        exit 1
    fi
fi

echo "Needs release: $NEEDS_RELEASE"
echo "$NEEDS_RELEASE" > "$DIST_DIR/needs_release.txt"
