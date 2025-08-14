#!/usr/bin/env bash
set -euxo pipefail
IMAGE="${1:-task2/node-app:latest}"
docker rm -f task2_app || true
docker run -d --name task2_app -p 3000:3000 "$IMAGE"
