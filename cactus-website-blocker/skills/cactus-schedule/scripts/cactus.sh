#!/bin/sh
# Runs the cactusctl tool bundled inside the Cactus Mac app: `cactus.sh status`, or
# `cactus.sh configure '<json>'`, which passes the JSON object to cactusctl on standard input.
# Exit 4: Cactus is not installed. Exit 5: this Cactus version has no cactusctl.
# Other exit codes and output come from cactusctl itself.

app="${CACTUS_APP:-}"
if [ -z "$app" ] && command -v mdfind >/dev/null 2>&1; then
  app="$(mdfind "kMDItemCFBundleIdentifier == 'app.cactus'" 2>/dev/null | head -n 1)"
fi
if [ -z "$app" ]; then
  for candidate in "/Applications/Cactus.app" "$HOME/Applications/Cactus.app"; do
    if [ -d "$candidate" ]; then
      app="$candidate"
      break
    fi
  done
fi

if [ -z "$app" ] || [ ! -d "$app" ]; then
  echo "Cactus is not installed on this computer. It is a separate Mac app for macOS 14 or later." >&2
  exit 4
fi

control="$app/Contents/Resources/cactusctl"
if [ ! -x "$control" ]; then
  echo "This version of Cactus has no cactusctl. Update Cactus from its menu, then try again." >&2
  exit 5
fi

if [ "$#" -eq 2 ] && [ "$1" = configure ]; then
  printf '%s\n' "$2" | "$control" configure
  exit $?
fi
exec "$control" "$@"
