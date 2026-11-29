#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || { [ "$1" != image ] && [ "$1" != build ]; }; then
    echo "Usage: sh update.sh image|build (run in the original Compose project)." >&2
    echo "For Dockge, update the existing stack. For docker run, see the README." >&2
    exit 2
fi

container=$(docker compose ps --all --quiet vte)
if [ -z "$container" ]; then
    echo "No existing vte service in this Compose project. Check the original deployment and README." >&2
    exit 1
fi

case "$1" in
    image) exec docker compose up -d --no-deps --no-build --pull always vte ;;
    build) exec docker compose up -d --no-deps --build vte ;;
esac
