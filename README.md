# Nothing lock screen clock

Shows the KDE Plasma 6 lock screen clock in **ArrowNS2**, the "Arrow Subway" font of the
Nothing *digital clock large* desktop widget, styled like the widget: white digits, no
separator (12:26 → `1226`), 12-hour time, no date. Everything else on the lock screen is
stock.

Tested on Plasma 6.8.3 (Nobara / Fedora 44, Wayland).

## How it works

Plasma 6 has no lock screen themes. `kscreenlocker_greet` loads its screen only from the
`Plasma/Shell` package `org.kde.plasma.desktop`. A look-and-feel theme's `contents/lockscreen`
is ignored. A copy of that package in `~/.local/share/plasma/shells/` takes the place of the
system one, so `install.sh`:

1. copies the system package with real files (a symlinked copy made the greeter fall back to
   KDE's "screen locker is broken" screen),
2. replaces `Clock {` in `LockScreenUi.qml` with `NothingClock {` (`lockscreen/NothingClock.qml`),
3. copies the font in from the installed widget. The font isn't stored in this repo.

`plasmashell` also loads that copy. Apart from the lock screen it is identical to the system
package, so the desktop doesn't change.

## Safety

- **Sandbox test first.** `install.sh` runs `test.sh`, which shows the lock screen in a nested
  X server (Xephyr) using a temporary copy. It checks that the screen isn't KDE's fallback screen
  before anything goes live. `./test.sh shot.png` runs the test on its own.
- **Update guard.** A copy doesn't follow Plasma updates. The installed package records a hash
  of the system package and the `kscreenlocker`/`plasma-workspace` versions. A systemd user
  `.path` unit, plus a check at login, removes the copy when these change, which brings back the
  stock lock screen. You get a notification; run `./install.sh` again to rebuild from the new
  Plasma files.
- **Recovery.** If a lock screen ever won't let you in: Ctrl+Alt+F3, log in, run
  `~/nothing-lockscreen-clock/uninstall.sh && loginctl unlock-session`, then Ctrl+Alt+F2.

## Files

| File | Purpose |
| --- | --- |
| `lockscreen/NothingClock.qml` | The clock. `use24HourFormat` and `showDate` are at the top. |
| `common.sh` | Paths, the build step and the fingerprint. |
| `test.sh` | Sandbox test plus screenshot. |
| `install.sh` / `uninstall.sh` | Turn it on or off. |
| `guard.sh`, `systemd/` | Update guard. |

Requirements: the Nothing clock widget (`com.jaxparrow07.nothingkdewidgets.digitalclocklarge`),
`Xephyr`, `xdotool` and PyQt6 for the test.
