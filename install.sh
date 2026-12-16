#!/bin/bash
# Test the lock screen in a sandbox, then install it and the update guard.
set -euo pipefail
source "$(dirname "$0")/common.sh"

if [ -e "$TARGET" ] && [ ! -f "$TARGET/$MARKER" ]; then
    die "$TARGET exists and was not made by this project; not touching it"
fi

echo "== Testing in a sandbox first"
"$REPO_DIR/test.sh" "${TMPDIR:-/tmp}/nothing-lockscreen-test.png" || die "sandbox test failed; nothing was installed"

echo "== Installing to $TARGET"
build_package "$TARGET.new"
rm -rf "$TARGET"
mv "$TARGET.new" "$TARGET"

echo "== Installing the update guard (systemd user units)"
units=$HOME/.config/systemd/user
mkdir -p "$units"
for f in "$REPO_DIR"/systemd/*; do
    sed "s|@REPO_DIR@|$REPO_DIR|g" "$f" > "$units/$(basename "$f")"
done
systemctl --user daemon-reload
systemctl --user enable nothing-lockscreen-guard.service >/dev/null
systemctl --user enable --now nothing-lockscreen-guard.path >/dev/null

cat <<MSG

Installed. Your next lock screen uses the ArrowNS2 clock.

If a lock screen ever won't let you in: press Ctrl+Alt+F3, log in, and run
    $REPO_DIR/uninstall.sh && loginctl unlock-session
then go back with Ctrl+Alt+F2.
MSG
