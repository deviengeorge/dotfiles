#!/bin/sh
# ponytail: `qs -c noctalia-shell ipc ...` fails to find the running instance
# (quickshell-git 0.2.1 path lookup bug). Select the instance by pid instead.
# Drop this wrapper and go back to `qs -c noctalia-shell ipc call` once fixed upstream.
pid=$(pgrep -x qs | head -1)
[ -n "$pid" ] || exit 1
exec qs ipc --pid "$pid" "$@"
