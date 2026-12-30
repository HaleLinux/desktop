# Hale desktop

What a person sees and uses after logging in to Plasma 6.8: the sky, the line at the bottom of the
screen, the command field, the side panel for talking to Memo, the activity stream and the calendar.

| directory | becomes | what it is |
|---|---|---|
| `module/` | `/usr/lib64/qt6/qml/org/halelinux/desktop/` | colours, words, ring, sheet and the connection to the session, shared by all parts |
| `plasmoids/` | `/usr/share/plasma/plasmoids/` | the strip and what stands on it: clock, side panel, field, stream; the dock of `ada` |
| `wallpapers/` | `/usr/share/plasma/wallpapers/` | the living sky, the wallpapers of Hale or an own picture, with the ring that shows what Memo is doing |
| `layout/` | `/usr/share/plasma/` | gives every new user and every new screen this desktop, once |
| `cmd/hale-field/` | `/usr/libexec/hale-field` | stands where Plasma expects its search window and leads to the field; `--mend` puts back lost parts of the strip |
| `systemd/` | `/usr/lib/systemd/user/` | starts `hale-field` where Plasma would start its search window, and `--mend` once after login |
| `defaults/` | `/usr/share/hale/` | which applications the field shows first |
| `tools/` | | Go programs that write `Tokens.js` and the cloud of the sky |
| `tests/fake-session/` | | plays `org.halelinux.Session1` for pictures and tests |
| `tests/session/` | | plays scenes in a whole Plasma without a screen, with real keys and a real pointer |

Colours, sizes and the ring are defined in the brand repository; `tokens/tokens.json` is a copy, and
`make check` compares the two when the repositories lie side by side. Everything talks only to
`org.halelinux.Session1` (contracts 4, 8 and 9 in the core repository) and works without it as well. Window
frames, colour schemes, the window switcher and the shell package that names this layout are in the
theme repository.

## Keys

| | |
|---|---|
| Meta, Alt+F1, Alt+Space, Alt+F2, or typing on the empty desktop | the field |
| Meta+M | the side panel; there Ctrl+N begins a new chat, Ctrl+Tab changes it, Escape closes |
| Meta+A | the stream |
| Meta+C | the calendar |
| Meta+Alt+P | the strip; Tab or the arrows go on, Escape leaves |

## The desktops

One set of widgets makes four desktops. `Hale.Look.style` says which one the person has, from the design they chose; the
contract is in chapter 8 of CONTRACTS.md in `core`.

| | |
|---|---|
| `line` | the line at the bottom that Hale had before 1.0 |
| `tan` | a strip on the left with the works of the person (virtual desktops of KWin), applications, Memo, status and clock; the day as a ring in the sky |
| `ada` | a bar at the top with menus and the island, a dock at the bottom |
| `pano` | a taskbar with a start button and a search field, a start menu with recent files and the month |

The strip is the same panel in all of them. `main.qml` of the strip loads `Level`, `Rail` or `Bars` for its arrangement, and
the widgets load their own face through `Hale.Front`, so changing the desktop loses no widget and needs no new login.
The island tells what Memo does and what is playing: small at rest, grown for five seconds when something begins, for as
long as Memo waits, and below the pointer. The glass of `ada` is drawn by `Hale.Glass`, a blurred copy of the wallpaper,
because a strip without a background of Plasma gets no blur from KWin.

The scenes `styles`, `styles-use` and `styles-new` show the desktops, use what only one of them has, and give each one to
somebody new.

## Looks that a person changed

The property `Look` of the session holds them as JSON, in the format of the design repository. `module/Design.js`
reads it, and whatever is broken or out of its limits becomes a value that works: a strip is 40 to 96 high and at
least 0.35 opaque, text is 0.8 to 2 times its size, and words keep a contrast of 4.5 to what they stand on. The
lock screen always has the looks of Hale.

Below the input of the side panel stands whom the next chat is with: Memo, or another assistant such as Claude or
Codex. The list behind that name comes from the property `Assistants` (CONTRACTS.md of `core`, chapter 4), leads to
signing in, and makes one the main assistant that the field asks too. Memo is always in it. A chat keeps its assistant.

Everything on the strip stands on one centre line, and the sheets lie free, 8 px from the strip and from the edge. Over
the sky of Hale the strip is a faint paper with a hairline. Over a window, a picture, a plain colour or a sky of the
other time of day it gets a ground, as dense as its words need to be read; the scene `ground` measures that. The scene
`buttons` presses every button of the strip and of the sheets, with the pointer and with the keys.

The field with its ring, the side panel, the stream, the status icons and the strip can look different but not go
away: edit mode does not offer to remove them, and once after login `hale-strip.service` puts back a missing one.
A desktop that somebody arranged without the strip is left alone.

## Window frame and settings

`native/` is C++ and becomes a part of the image of its own: the window frame `org.halelinux.frame`, which has the shape of each
desktop, and `hale-settings`, KDE's pages in one window that is arranged like the desktop around it. Both have to fit exactly the Qt
and KDE of the image, so `image/build/15-native.sh` compiles them against those packages; `make -C native check` does it wherever the
headers are. The image leads everything that calls KDE's `systemsettings` to `hale-settings`. Their scenes are in `native/tests`.

## Building

Needs Go 1.27, for the checks also Qt 6.12 and Plasma 6.8.

    make build                       # writes build/root
    make check                       # formatting, linting and tests, see tests/lint.sh; ends with the scenes
    make session                     # the scenes alone; tests/session/run.sh plays others and explains itself
    make install DESTDIR=/some/tree  # copies files, starts nothing

The scenes need `bwrap`, `dbus-daemon` and Plasma. Without them `make session` fails, and `make check` says as its last word
that they were not played: then nobody has tried what a person sees.

The compiled shaders (`*.qsb`) are part of the repository, because the machine that builds the image
has no Qt. `tools/shaders.sh` writes them again after a change.

## Licence

GPL-3.0-or-later, see `LICENSE`.
