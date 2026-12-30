# The window frame in its three shapes, used with a real pointer. How to play it: lib.sh. SCHEME= names other colours,
# WALL= another wallpaper, PLACE= where the window stands, ZOOM= the scale of the screen.
. /scenes/lib.sh
mkdir -p ~/Belgeler; echo Merhaba > ~/Belgeler/not.txt
[[ -z ${SCHEME:-} ]] || plasma-apply-colorscheme "$SCHEME"
[[ -z ${WALL:-} ]] || plasma-apply-wallpaperimage "$WALL"
kwrite ~/Belgeler/not.txt > /shot/kwrite.log 2>&1 &
wait_for kwrite
dolphin ~ > /shot/dolphin.log 2>&1 &
wait_for dolphin

read -r X Y WIDE HIGH <<< "${PLACE:-80 50 600 380}"
back() { put dolphin "$X" "$Y" "$WIDE" "$HIGH"; }
is() { local now; now=$(state dolphin); [[ $now == $1 ]] || { echo "it is: $now"; false; }; }
# at_ X Y WIDTH HEIGHT: the window stands there. At a scale of 1.25 KWin moves edges to the next dot of the screen, hence the one pixel.
at_() { local now; now=$(state dolphin); awk -v want="$*" '{ split(want, w, " "); bad = $1 != "false" || $2 != 0; for (i = 1; i <= 4; i++) { d = $(i + 2) - w[i]; if (d >= 1 || d <= -1) bad = 1 } exit bad }' <<< "$now" || { echo "it is: $now"; false; }; }
for shape in "tan 22 46 -98 -62 -26" "ada 24 42 56 82 30" "pano 11 40 -115 -69 -23"; do
    read -r name radius high min max close <<< "$shape"
    put kwrite $((X + WIDE - 140)) $((Y + 160)) 560 330; back
    frame "$name" "$radius"
    at() { echo $((X + ($1 < 0 ? WIDE : 0) + $1)) $((Y + high / 2)); }
    shot "$name"
    hands move $(at "$close") wait 4000 & sleep 1.5; shot "$name-close"; wait $!
    hands move $(at "$max") wait 300 click wait 700
    check "$name: the button makes the window large" is "false 3 0 0 *"
    shot "$name-large"
    back; hands move $(at "$min") wait 300 click wait 700
    check "$name: the button puts the window away" is "true *"
    back; hands move $(at 300) wait 300 click wait 60 click wait 900
    check "$name: a double click on the title makes it large" is "false 3 0 0 *"
    back; hands move $(at 300) wait 300 down wait 200 move $((X + 340)) $((Y + 60 + high / 2)) wait 300 up wait 500
    check "$name: the title moves it" at_ $((X + 40)) $((Y + 60)) $WIDE $HIGH
    back; hands move $((X + WIDE + 3)) $((Y + 200)) wait 300 down wait 200 move $((X + WIDE + 43)) $((Y + 200)) wait 300 up wait 500
    check "$name: its edge makes it wider" at_ $X $Y $((WIDE + 40)) $HIGH
    back; kwin 'workspace.slotWindowQuickTileLeft()'; sleep 1; shot "$name-half"
    back
done
hands move $(at 300) wait 300 rightclick wait 4000 & sleep 2.5; shot menu; wait $!; hands key Escape wait 500
back; hands move $(at "$close") wait 300 click wait 500
check "the button closes the window" until_ 10 gone dolphin

# Every other button that KDE offers, one of them pressed.
kwin 'for (const w of of("kwrite")) w.keepAbove = true'
put kwrite "$X" "$Y" "$WIDE" "$HIGH"; frame tan 22; kset kwinrc org.kde.kdecoration2 ButtonsOnLeft MSF; kset kwinrc org.kde.kdecoration2 ButtonsOnRight HBLIAX
gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.reconfigure > /dev/null; sleep 1; shot all-buttons
check "KWin runs on" gdbus call --session -d org.kde.KWin -o /KWin -m org.freedesktop.DBus.Peer.Ping
