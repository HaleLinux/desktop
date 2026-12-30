# The three desktops tan, ada and pano: the strip goes where each wants it, everything on it stays, sheets open
# beside it, and the way back to the first desktop leaves nothing behind.
say() { [[ $FAKE_LANG == tr ]] && echo "$1" || echo "$2"; }
wear() { # STYLE LOCATION HEIGHT
    printf '[Look]\nStyle=%s\n' "$1" > ~/.config/halerc
    local look="{}"; [[ $1 == line ]] || look=$(cat "/scenes/looks/$1.json")
    play Look "$look"
    script "const s = panels().find(p => p.type === 'org.halelinux.strip'); s.location = '$2'; s.height = $3;
        const docks = panels().filter(p => p.type === 'org.halelinux.dock');
        if ('$1' === 'ada') { if (docks.length === 0) loadTemplate('org.halelinux.dock.layout'); } else docks.forEach(d => d.remove());" >/dev/null
    local kind=sky picture=
    for picture in /usr/share/wallpapers/Hale${1^} ""; do [[ -d $picture ]] && kind=picture && break; done
    script "const d = desktops()[0]; d.wallpaperPlugin = 'org.halelinux.wallpaper'; d.currentConfigGroup = ['Wallpaper', 'org.halelinux.wallpaper', 'General'];
        d.writeConfig('Kind', '$kind'); d.writeConfig('Picture', '$picture'); d.reloadConfig()" >/dev/null
    sleep 2.5
}
panels_are() { local got; got=$(script "print(panels().map(p => p.type.split('.').pop() + ' ' + p.location).sort().join())" | grep -oE "(dock|strip) [a-z]+" | paste -sd,); [[ $got == "$1" ]] || { echo "note panels: $got"; return 1; }; }
widgets_are() { local got; got=$(script "print(panels().find(p => p.type === 'org.halelinux.strip').widgets().map(w => w.type).sort().join())"); [[ $got == *"$1"* ]] || { echo "note widgets: $got"; return 1; }; }
all="org.halelinux.clock,org.halelinux.field,org.halelinux.flow,org.halelinux.panel,org.kde.plasma.systemtray"
until_ 20 see is "$(say Akış Activity)" button; kbuildsycoca6 >/dev/null 2>&1; sleep 2

small=76; ((W / ${SCALE%.*} >= 1400)) && small=244
for one in "tan left $small" "ada top 40" "pano bottom 52"; do
    read -r style place high <<< "$one"
    wear "$style" "$place" "$high"
    if [[ $style == ada ]]; then check "ada has its bar and its dock" panels_are "dock bottom,strip top"; else check "$style has one strip on its side" panels_are "strip $place"; fi
    check "$style keeps every widget" widgets_are "$all"
    shot "$style"
    dolphin ~ >/dev/null 2>&1 & sleep 3; kwrite >/dev/null 2>&1 & sleep 3
    shot "$style-windows"
    hands press Meta wait 1500; shot "$style-field"
    hands type "$(say belge doc)" wait 1800; shot "$style-search"
    hands press Escape press Escape wait 500 press Meta C wait 1200; shot "$style-clock"
    hands press Escape wait 500 press Meta A wait 1200; shot "$style-flow"
    hands press Escape wait 500 press Meta M wait 1500; shot "$style-memo"
    hands press Meta M wait 500
    pkill -x dolphin; pkill -x kwrite; sleep 1
done
wear line bottom 56
check "the first desktop comes back whole" panels_are "strip bottom"
check "and keeps every widget" widgets_are "$all"
shot line
