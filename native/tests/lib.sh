# What the scenes in this folder share. They are played on a build machine in a whole Plasma without a screen:
#
#   bash tooling/colab/shot.sh -r TREE -b TOOLS:/tools -b desktop/native/tests:/scenes -p desktop/native/tests/frame.sh \
#        -e KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 -e 'QT_LOGGING_RULES=js.debug=true;kwin_scripting.debug=true' /some/folder/x.png
#
# TREE is an unpacked Hale with "make -C native install DESTDIR=TREE" laid over it, TOOLS a folder with ../../tests/hands and see,
# built. Each line that begins with "ok" or "NOT OK" is an answer; pictures lie beside x.png.
export PATH=/tools:$PATH
until_() { local end=$((SECONDS + $1)); shift; while ((SECONDS < end)); do "$@" && return 0; sleep 0.25; done; return 1; }
check() { local text=$1; shift; if "$@"; then echo "ok $text"; else echo "NOT OK $text"; fi; }
kset() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }

# Runs a line of JavaScript in KWin. What it prints comes back.
kwin() {
    local id=k$RANDOM$RANDOM number
    echo "const say = (...words) => print('$id', ...words); const of = name => workspace.windowList().filter(w => w.normalWindow && String(w.resourceClass).includes(name)); $1" > "/tmp/$id.js"
    number=$(gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.loadScript "/tmp/$id.js" $id | tr -dc 0-9)
    gdbus call --session -d org.kde.KWin -o "/Scripting/Script$number" -m org.kde.kwin.Script.run > /dev/null; sleep 0.3
    gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.unloadScript $id > /dev/null
    sed -n "s/^.*$id //p" /shot/kwin.log
}
# From now on "see" tells what a screen reader finds. To be called before the program starts.
listen() { gdbus call --session -d org.a11y.Bus -o /org/a11y/bus -m org.freedesktop.DBus.Properties.Set org.a11y.Status IsEnabled '<true>' > /dev/null; }
there() { [[ $(kwin "say(of('$1').length)") == [1-9]* ]]; }
gone() { ! there "$1"; }
wait_for() { until_ 60 there "$1" || echo "NOT OK there is no window of $1"; sleep 2; }
# put NAME X Y WIDTH HEIGHT: the window as one finds it, neither tiled nor maximised, and in front
put() { kwin "for (const w of of('$1')) { w.minimized = false; w.tile = null; w.setMaximize(false, false); w.frameGeometry = {x: $2, y: $3, width: $4, height: $5}; workspace.activeWindow = w; }"; }
# state NAME: minimised maximised(0-3) x y width height
state() { kwin "for (const w of of('$1')) say(w.minimized, w.maximizeMode, w.frameGeometry.x, w.frameGeometry.y, w.frameGeometry.width, w.frameGeometry.height)" | tail -1; }
frame() {   # frame SHAPE RADIUS
    local left=M right=IAX
    if [[ $1 == ada ]]; then left=XIA right=; fi
    kset kwinrc HaleFrame Shape "$1"; kset kwinrc HaleFrame Radius "$2"
    kset kwinrc org.kde.kdecoration2 library org.halelinux.frame
    kset kwinrc org.kde.kdecoration2 ButtonsOnLeft $left; kset kwinrc org.kde.kdecoration2 ButtonsOnRight "$right"
    gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.reconfigure > /dev/null; sleep 1
}
# ZOOM=1.25 is the scale of the screen. The -x of shot.sh does not last: KDE's own service sets it back to 1.
if [[ -n ${ZOOM:-} ]]; then kscreen-doctor "output.1.scale.$ZOOM" > /shot/zoom.log 2>&1; sleep 3; grep -ho "Scale: *[0-9.]*" <(kscreen-doctor -o | sed 's/\x1b\[[0-9;]*m//g') | sed "s/^/ok the screen has /"; fi
hands wait 1000000 > /dev/null 2>&1 &   # one pointer stays for the whole session, as on a real computer
