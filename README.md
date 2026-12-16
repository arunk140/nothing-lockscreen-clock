# Nothing lock screen clock

Use the **ArrowNS2** ("Arrow Subway") digits from the
[Nothing KDE widgets](https://github.com/jaxparrow07/nothing-kde-widgets) desktop clock for the
**KDE Plasma 6 lock screen** clock. The rest of the lock screen stays stock.

![The lock screen clock showing 1232 in ArrowNS2](docs/screenshot.png)

- Looks like the widget: white tiled digits, no separator (12:32 → `1232`), 12-hour time.
- Only the clock changes. The password box, user picture, media controls and wallpaper are untouched.
- Tested in a sandbox before anything goes live, so a broken build can't lock you out.
- Switches itself off when Plasma updates instead of leaving an outdated lock screen.

Tested on Plasma 6.8.3 (Fedora 44 / Nobara, Wayland).

## Requirements

- KDE Plasma 6
- The **Nothing Digital Clock Large** widget from
  [nothing-kde-widgets](https://github.com/jaxparrow07/nothing-kde-widgets), installed for your
  user. The font is copied from it and is not part of this repo.
- For the sandbox test: Xephyr, xdotool and PyQt6

  ```bash
  sudo dnf install xorg-x11-server-Xephyr xdotool python3-pyqt6-base   # Fedora / Nobara
  ```

## Install

```bash
git clone https://github.com/arunk140/nothing-lockscreen-clock.git ~/nothing-lockscreen-clock
cd ~/nothing-lockscreen-clock
./install.sh
```

`install.sh`:

1. builds the lock screen in a temporary folder,
2. runs it in a nested X server (a small window appears for a few seconds) and checks that it
   loaded and isn't KDE's "screen locker is broken" fallback screen,
3. only then installs it, along with the update guard (two systemd user units).

Lock your screen (Meta+L) to see it.

Keep the cloned folder: the update guard and the recovery command run from it.

## After a Plasma update

When Plasma's lock screen files change, the copy is removed and you see the stock lock screen.
You also get a "Lock screen clock switched off" notification. To turn it back on, rebuild it
from the new files:

```bash
~/nothing-lockscreen-clock/install.sh
```

## Settings

At the top of `lockscreen/NothingClock.qml`:

| Property | Default | |
| --- | --- | --- |
| `use24HourFormat` | `false` | `true` for 24-hour time (`1432`) |
| `showDate` | `false` | Show the stock date below the clock, in your normal font |

Run `./install.sh` after changing them.

## Uninstall

```bash
~/nothing-lockscreen-clock/uninstall.sh
```

This removes the copy and the systemd units. It only deletes a package this project made.

## If the lock screen won't let you in

1. Press **Ctrl+Alt+F3** and log in on the text console.
2. Run `~/nothing-lockscreen-clock/uninstall.sh && loginctl unlock-session`
3. Press **Ctrl+Alt+F2** (or F1) to go back to your desktop.

## How it works

Plasma 6 has no lock screen themes. `kscreenlocker_greet` loads its screen only from the
`Plasma/Shell` package `org.kde.plasma.desktop`. The `contents/lockscreen` folder of a
look-and-feel theme is ignored. A package with the same id in `~/.local/share/plasma/shells/`
takes the place of the system one, so the installer:

1. copies `/usr/share/plasma/shells/org.kde.plasma.desktop` there with real files. A copy made
   of symlinks makes the greeter fall back to its built-in "broken" screen.
2. changes the one `Clock {` in `LockScreenUi.qml` to `NothingClock {`,
3. adds `NothingClock.qml` and `ArrowNS2.ttf`,
4. records a fingerprint: a hash of the system package plus the `kscreenlocker` and
   `plasma-workspace` package versions.

`plasmashell` also loads this copy. Apart from the lock screen it is identical to the system
package, so the desktop doesn't change. That is why it must not outlive a Plasma update:
`nothing-lockscreen-guard.path` watches the system package, and `nothing-lockscreen-guard.service`
also runs at login. Both run `guard.sh`, which removes the copy if the fingerprint no longer
matches.

| File | Purpose |
| --- | --- |
| `lockscreen/NothingClock.qml` | The clock |
| `common.sh` | Paths, the build step and the fingerprint |
| `test.sh` | Sandbox test. `./test.sh shot.png` saves a screenshot. |
| `install.sh` / `uninstall.sh` | Turn it on or off |
| `guard.sh`, `systemd/` | Update guard |

## Credits

- ArrowNS2 font and the clock design:
  [nothing-kde-widgets](https://github.com/jaxparrow07/nothing-kde-widgets) by Jack Faith.
- `NothingClock.qml` is based on `Clock.qml` from KDE's `org.kde.breeze.components`
  (LGPL-2.0-or-later).

Not affiliated with Nothing or KDE.
