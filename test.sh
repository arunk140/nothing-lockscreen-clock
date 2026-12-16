#!/bin/bash
# Build the lock screen into a temporary folder and run it in a sandboxed
# X server (Xephyr). Your real lock screen is not touched.
#
#   ./test.sh [screenshot.png]
#
# Exits 0 only if the custom lock screen loaded (not KDE's fallback screen).
set -euo pipefail
source "$(dirname "$0")/common.sh"

out=${1:-$PWD/lockscreen-test.png}
work=$(mktemp -d)
cleanup() {
    [ -n "${GPID:-}" ] && kill "$GPID" 2>/dev/null || true
    [ -n "${XPID:-}" ] && kill "$XPID" 2>/dev/null || true
    rm -rf "$work"
}
trap cleanup EXIT

# Real XDG_DATA_HOME is left alone; the greeter looks in $work first.
build_package "$work/data/plasma/shells/$SHELL_ID"

command -v Xephyr >/dev/null || die "Xephyr is needed for the test (dnf install xorg-x11-server-Xephyr)"
Xephyr -displayfd 3 -screen 1280x720 -ac -nolisten tcp 3>"$work/display" >"$work/xephyr.log" 2>&1 &
XPID=$!
for _ in $(seq 50); do [ -s "$work/display" ] && break; sleep 0.1; done
[ -s "$work/display" ] || die "Xephyr did not start: $(cat "$work/xephyr.log")"
D=:$(head -n1 "$work/display")

env -u WAYLAND_DISPLAY DISPLAY="$D" QT_QPA_PLATFORM=xcb XDG_DATA_HOME="$work/data" \
    /usr/libexec/kscreenlocker_greet --testing >"$work/greet.log" 2>&1 &
GPID=$!
sleep 5

# KDE's fallback "screen locker is broken" window is tiny (160x160); the real
# lock screen fills its window (800x600 without a window manager).
geom=$(env -u WAYLAND_DISPLAY DISPLAY="$D" xdotool search --onlyvisible --name '' getwindowgeometry %@ 2>/dev/null | awk '/Geometry/{print $2}' | sort -t x -k1,1n | grep -v '^1280x720$' | tail -n1 || true)

env -u WAYLAND_DISPLAY DISPLAY="$D" QT_QPA_PLATFORM=xcb python3 -I - "$out" <<'PY'
import sys
from PyQt6.QtWidgets import QApplication
app = QApplication([])
app.primaryScreen().grabWindow(0).save(sys.argv[1])
PY

echo "screenshot: $out"
echo "greeter window: ${geom:-none}"
w=${geom%x*}
if [ -z "$geom" ] || [ "$w" -lt 400 ]; then
    echo "FAIL: the lock screen fell back to KDE's built-in screen. Log:" >&2
    cat "$work/greet.log" >&2
    exit 1
fi
echo "PASS"
