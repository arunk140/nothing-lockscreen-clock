#!/bin/bash
# Run by systemd at login and whenever Plasma's shell package changes.
# If Plasma was updated since install, remove the copy so the lock screen
# falls back to the stock one instead of an outdated (possibly broken) copy.
set -uo pipefail
source "$(dirname "$0")/common.sh"

[ -f "$TARGET/$MARKER" ] || exit 0
[ "$(cat "$TARGET/$MARKER")" = "$(fingerprint)" ] && exit 0

rm -rf "$TARGET"
rmdir "$(dirname "$TARGET")" 2>/dev/null
msg="Plasma was updated, so the ArrowNS2 lock screen clock was switched off. Run $REPO_DIR/install.sh to turn it back on."
echo "$msg"
notify-send -a "Lock screen clock" -i system-lock-screen "Lock screen clock switched off" "$msg" 2>/dev/null || true
