#!/bin/sh
set -eu

site_dir=$(CDPATH= cd -- "$(dirname -- "$0")/site" && pwd)

if docker container inspect nginx-tinh >/dev/null 2>&1; then
    docker container rm -f nginx-tinh >/dev/null
fi

docker run -d \
    --name nginx-tinh \
    --restart always \
    -p 8083:80 \
    -v "$site_dir:/usr/share/nginx/html:ro" \
    nginx:1.26-alpine
