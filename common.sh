# Shared settings for the scripts in this folder. Source it, don't run it.

SHELL_ID=org.kde.plasma.desktop
SYS_PKG=/usr/share/plasma/shells/$SHELL_ID
DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
TARGET=$DATA_HOME/plasma/shells/$SHELL_ID
MARKER=.nothing-lockscreen-clock    # file inside the package that marks it as ours
FONT_SRC=${FONT_SRC:-$DATA_HOME/plasma/plasmoids/com.jaxparrow07.nothingkdewidgets.digitalclocklarge/contents/fonts/arrow_subway.ttf}
REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# One hash over every file of the system shell package. If Plasma updates
# any of them, the copy is out of date.
# The lock screen program's version is included too, since a new kscreenlocker
# may expect a newer lock screen.
fingerprint() {
    {
        (cd "$SYS_PKG" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum)
        rpm -q kscreenlocker plasma-workspace 2>/dev/null || true
    } | sha256sum | cut -d' ' -f1
}

die() { echo "error: $*" >&2; exit 1; }

# build_package DEST: write a full copy of the system shell package to DEST
# with the lock screen clock replaced.
build_package() {
    local dest=$1
    [ -f "$SYS_PKG/contents/lockscreen/LockScreenUi.qml" ] || die "system lock screen not found at $SYS_PKG"
    [ -f "$FONT_SRC" ] || die "ArrowNS2 font not found at $FONT_SRC (is the Nothing clock widget installed?)"
    rm -rf "$dest"
    mkdir -p "$(dirname "$dest")"
    cp -r --no-preserve=ownership "$SYS_PKG" "$dest"   # real files, no symlinks: symlinks broke the greeter
    chmod -R u+w "$dest"
    local ui=$dest/contents/lockscreen/LockScreenUi.qml
    local n
    n=$(grep -c '^ *Clock {$' "$ui")
    [ "$n" = 1 ] || die "expected one 'Clock {' in LockScreenUi.qml, found $n; Plasma changed, update the patch"
    sed -i 's/^\( *\)Clock {$/\1NothingClock {/' "$ui"
    cp "$REPO_DIR/lockscreen/NothingClock.qml" "$dest/contents/lockscreen/"
    cp "$FONT_SRC" "$dest/contents/lockscreen/ArrowNS2.ttf"
    fingerprint > "$dest/$MARKER"
}
