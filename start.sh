#!/bin/sh
# Reads the target from /config/url.txt on every start, so after editing the
# file, pressing Start in Docker Desktop tunnels the new address.
#   3000                     -> http://host.docker.internal:3000
#   localhost:5173           -> http://host.docker.internal:5173
#   http://localhost:8080    -> http://host.docker.internal:8080
#   https://example.local    -> used as is
target=$(grep -v '^[[:space:]]*#' /config/url.txt 2>/dev/null | tr -d '\r' | grep -m1 '[^[:space:]]' | tr -d '[:space:]')
if [ -z "$target" ]; then
  echo "No target in config/url.txt. Put a port (3000) or URL (http://localhost:3000) in it, then start again."
  exit 1
fi
case "$target" in
  *://*) ;;
  *[!0-9]*) target="http://$target" ;;
  *) target="http://localhost:$target" ;;
esac
# "localhost" inside the container is the container itself; the laptop is host.docker.internal
target=$(echo "$target" | sed -E 's#://(localhost|127\.0\.0\.1)([:/]|$)#://host.docker.internal\2#')

echo "=================================================================="
echo " Tunnelling: $target"
echo " Your public link is inside the box below (it ends in trycloudflare.com)."
echo " Anyone with the link can open the site. Stop the container to close it."
echo "=================================================================="
# a 502 "Bad gateway" page means nothing answered here, so say so up front
if ! wget -q -T 3 -O /dev/null "$target" 2>/dev/null && ! wget -q -T 3 -S -O /dev/null "$target" 2>&1 | grep -q 'HTTP/'; then
  echo " WARNING: nothing is answering at $target"
  echo " Start that app first, or fix the port in config/url.txt, then restart this container."
  echo "=================================================================="
fi
exec cloudflared tunnel --no-autoupdate --url "$target"
