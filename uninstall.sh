#!/bin/bash
# Go back to the stock lock screen and remove the update guard.
set -uo pipefail
source "$(dirname "$0")/common.sh"

systemctl --user disable --now nothing-lockscreen-guard.path nothing-lockscreen-guard.service >/dev/null 2>&1
rm -f "$HOME"/.config/systemd/user/nothing-lockscreen-guard.{path,service}
systemctl --user daemon-reload 2>/dev/null

if [ -f "$TARGET/$MARKER" ]; then
    rm -rf "$TARGET" "$TARGET.new"
    rmdir "$(dirname "$TARGET")" 2>/dev/null
    echo "Removed $TARGET; the stock lock screen is back."
elif [ -e "$TARGET" ]; then
    echo "$TARGET was not made by this project; left it alone." >&2
else
    echo "Nothing installed."
fi
