#!/bin/sh
# Builds Talishar-FE (mounted at /app) into /dist for Caddy, used by docker-compose.pi.yml.
# Skips the build when /dist already holds the current Talishar-FE commit built with the
# same VITE_* settings (the backend URL is baked into the build), so a reboot does not
# rebuild for minutes but a new PI_HOSTNAME does. Set FORCE_FRONTEND_BUILD=1 to rebuild
# anyway (e.g. after uncommitted changes in Talishar-FE).
set -e

commit=$(git -c safe.directory=/app -C /app rev-parse HEAD 2>/dev/null || echo unknown)
build_key="$commit $(env | grep '^VITE_' | sort | tr '\n' ' ')"
if [ "$FORCE_FRONTEND_BUILD" != "1" ] && [ "$commit" != "unknown" ] \
  && [ -f /dist/index.html ] && [ "$(cat /dist/.talishar-fe-build 2>/dev/null)" = "$build_key" ]; then
  echo "Frontend already built for Talishar-FE $commit with these settings, skipping."
  exit 0
fi

npm install
npm run build -- --outDir /dist --emptyOutDir
echo "$build_key" > /dist/.talishar-fe-build
echo "Frontend built for Talishar-FE $commit (backend: https://$VITE_BACKEND_URL/$VITE_BACKEND_DIRECTORY/)."
