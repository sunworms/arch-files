#!/usr/bin/env bash
# sudo scripts/switch.sh                 run decman, in the new base and live
# sudo scripts/switch.sh --only files    same, passing flags to decman
# sudo scripts/switch.sh passwd sunny    run any other command in both
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }
repo=$(cd "$(dirname "$0")/.." && pwd)

# Bare flags (--only files, --skip aur, ...) are decman flags.
if (( $# == 0 )) || [[ $1 == -* ]]; then
    set -- decman "$@"
fi
# A dry run changes nothing, so don't build (and rotate) a new base for it.
if [[ $1 == decman && " $* " =~ \ --(dry-run|print)\  ]]; then
    exec "$@"
fi

"$repo/scripts/rebase.sh" "$@"   # persistent; stops here if it fails
"$@"                             # live
