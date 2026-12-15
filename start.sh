#!/bin/bash
# Update Freenet (best effort), then run the node; when it exits with code 42 a new version is out: update and restart.
# Any other exit stops the container, and CapRover restarts it.

# update now, so the node does not restart ~20 s after boot; bounded and non-fatal (exit 2 = already up to date)
timeout 300 freenet update; code=$?
[ "$code" -eq 0 ] || [ "$code" -eq 2 ] || echo "freenet update: exit $code, starting the installed version"

while true; do
  # the node's per-callsite rate-limit notices are ~10 lines/30 s of noise; process substitution keeps freenet's own exit code in $?
  freenet > >(grep --line-buffered -v 'RATE LIMIT per-callsite') 2>&1
  code=$?
  if [ "$code" -eq 42 ]; then
    echo "freenet update detected (exit 42), running freenet update..."
    freenet update || [ $? -eq 2 ] || exit 1 # 2 = already up to date
    continue
  fi
  exit "$code"
done
