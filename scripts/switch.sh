#!/usr/bin/env bash
# sudo scripts/switch.sh                 run decman, in the new base and live
# sudo scripts/switch.sh passwd sunny    run any other command in both
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }
repo=$(cd "$(dirname "$0")/.." && pwd)

if (( $# == 0 )); then
    set -- decman
fi

"$repo/scripts/rebase.sh" "$@"   # persistent; stops here if it fails
"$@"                             # live
