# What only one of the three desktops has, used with the pointer: works that come and go in tan, the dock and the
# island of ada, the start button of pano.
say() { [[ $FAKE_LANG == tr ]] && echo "$1" || echo "$2"; }
wear() { # STYLE LOCATION HEIGHT
    printf '[Look]\nStyle=%s\n' "$1" > ~/.config/halerc
    play Look "$(cat "/scenes/looks/$1.json")"
    script "const s = panels().find(p => p.type === 'org.halelinux.strip'); s.location = '$2'; s.height = $3;
        const docks = panels().filter(p => p.type === 'org.halelinux.dock');
        if ('$1' === 'ada') { if (docks.length === 0) loadTemplate('org.halelinux.dock.layout'); } else docks.forEach(d => d.remove());" >/dev/null
    sleep 2
}
click() { local at; at=$(see at "$1" button) || { echo "NOT OK there is no button $1"; return 1; }; hands move $at click wait 900; }
works() { [[ $(gdbus call --session -d org.kde.KWin -o /VirtualDesktopManager -m org.freedesktop.DBus.Properties.Get org.kde.KWin.VirtualDesktopManager count | tr -dc '0-9 ' | awk '{ print $NF }') == "$1" ]]; }
until_ 20 see is "$(say Akış Activity)" button; sleep 2

small=76; ((W / ${SCALE%.*} >= 1400)) && small=244
wear tan left $small
click "$(say "Yeni iş" "New work")"
check "a new work is one more desktop" until_ 5 works 2
sleep 1; shot tan-two
now() { gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.currentDesktop | grep -q "($1,"; }
check "and one is there at once" until_ 3 now 2
hands press Meta wait 900; shot tan-field; hands press Escape wait 400
if ((small == 244)); then
    # over a card comes the way to close it
    hands move 120 200 click wait 900; shot tan-hover
    check "a click on the first card leads back" until_ 3 now 1
    click "$(say "Bu işi kapat*" "Close this one*")"
    check "closing it leaves the other" until_ 5 works 1
fi

wear ada top 40
play Scene waiting; sleep 2.5; shot ada-waiting
check "the island asks while Memo waits" see is "$(say Göster Show)" button
play Scene idle; sleep 1.5; shot ada-idle
# a song shows itself for a moment, goes back to its place and comes again below the pointer
play Song "Kara Sevda" "Barış Manço"; sleep 2; shot ada-song
check "the island shows what begins to play" see is "$(say Duraklat Pause)" button
sleep 5.5; shot ada-song-small
no() { ! "$@"; }
check "and becomes small again" no see is "$(say Duraklat Pause)" button
hands move $((W / 2)) 20 wait 900 move $((W / 2 + 3)) 24 wait 200 & sleep 0.8; shot ada-song-again; wait %% 2>/dev/null
hands move $((W / 2)) 20 wait 700 move $((W / 2 + 154)) 44 wait 300 click wait 700
check "its button stops the music" grep -q "player Paused" /logs/fake.log
play Song "" ""; hands move 300 600 wait 900
click "$(say "Bütün uygulamalar" "All apps")"
check "the dock opens the applications" see is "$(say "Komut alanı" "Command field")" text
shot ada-dock; hands press Escape wait 500

wear pano bottom 52
click "$(say Başlat Start)"
check "the start button opens the start menu" see is "$(say "Komut alanı" "Command field")" text
shot pano-start; hands press Escape wait 500
