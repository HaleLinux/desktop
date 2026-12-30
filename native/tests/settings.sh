# The settings, used with a real pointer and real keys, in Turkish. How to play it: lib.sh. SCHEME= names other colours.
. /scenes/lib.sh
[[ -z ${SCHEME:-} ]] || plasma-apply-colorscheme "$SCHEME"
app=halelinux.settings log=/shot/settings.log
frame tan 18; kset halerc Look Style tan
mine() { see tree settings | grep -v 'hidden$'; }        # what a screen reader finds in it: role | name | description | x,y,width,height | states
shows() { mine | awk -F ' [|] ' -v name="$1" '$2 == name { found = 1 } END { exit !found }'; }
says() { until_ 12 shows "$1"; }
quiet() { ! shows "$1"; }
has() { [[ $(kreadconfig6 --file "$1" --group "$2" --key "$3") == "$4" ]]; }
# tap NAME: a click in its middle. A screen reader counts from the corner of the window, the pointer from that of the screen.
# A question is there twice, first by itself and then as a part of the window behind it: the first one counts.
tap() {
    local x y left top
    says "$1" || { echo "NOT OK there is no $1"; return 1; }
    sleep 0.5; read -r x y <<< "$(mine | awk -F ' [|] ' -v name="$1" '$2 == name { split($4, p, ","); if (p[3] > 0 && !at) at = int(p[1] + p[3] / 2) " " int(p[2] + p[4] / 2) } END { print at }')"
    read -r left top <<< "$(kwin "const w = workspace.activeWindow; say(Math.round(w.clientGeometry.x), Math.round(w.clientGeometry.y))" | tail -1)"
    hands move $((x + left)) $((y + top)) wait 200 click wait 700
}
place() { kwin "for (const w of of('$app')) { w.frameGeometry = {x: 40, y: 20, width: 1100, height: 690}; workspace.activeWindow = w }"; sleep 1; }

listen; hale-settings > $log 2>&1 &
until_ 60 there $app; sleep 3; place
check "the start shows what is changed most" says "Bluetooth"
shot start
hands type 'gurultu' wait 500; check "a word without an answer says so" says "“gurultu” için bir şey yok. Başka bir sözcük dene."
hands key Escape wait 300 type 'bildirim' wait 600 key Return wait 3000
check "searching and Enter open a page" says "Rahatsız Etmeyin Kipi"

# a page made with QML
tap "Geçmişte göster"; shot changed
tap "Uygula"
check "a change is saved" until_ 8 has plasmanotifyrc Notifications LowPriorityHistory true
tap "Geçmişte göster"; hands press Alt Left wait 900
check "leaving with changes asks" says "Bu sayfada yaptığın değişiklikler uygulanmadı."
shot question
tap "Sayfada kal"; check "staying closes the question" until_ 8 quiet "Sayfada kal"
check "and keeps the page and the change" says "Rahatsız Etmeyin Kipi"
kset halerc Look Style ada; sleep 3; shot changed-ada
check "a change of the desktop keeps the page" says "Rahatsız Etmeyin Kipi"
hands press Alt Left wait 900; tap "Değişiklikleri bırak"
check "leaving them out leaves" until_ 8 quiet "Rahatsız Etmeyin Kipi"
check "and saves nothing" has plasmanotifyrc Notifications LowPriorityHistory true

# a second start, and a page made of widgets
hale-settings kcm_recentFiles; sleep 4; shot widgets
check "a second start uses the same window" test "$(kwin "say(of('$app').length)" | tail -1)" = 1
check "and opens its page" says "Son açtıkların"

# another style, by keyboard alone
kset halerc Look Style pano; sleep 3; hands press Tab wait 200 press Down wait 200 press Return wait 1500; shot keyboard
check "Tab, an arrow and Enter open an area" says "Yazıcılar"
hands press Alt F4 wait 1500; check "Alt+F4 ends it" until_ 8 gone $app
check "nothing of its own went wrong" bash -c "! grep 'did not open\|qrc:/qml/' $log"
