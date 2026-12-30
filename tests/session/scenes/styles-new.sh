# Somebody new gets the panels of their desktop, and what went missing or stands in the wrong place comes back there.
say() { [[ $FAKE_LANG == tr ]] && echo "$1" || echo "$2"; }
mend() { /usr/libexec/hale-field --mend; }
has() { [[ $(script "print(panels().map(p => p.type.replace('org.halelinux.', '') + ' ' + p.location + ' ' + p.height).sort().join(', '))" | tr -d "()'\n" | sed 's/,$//;s/\\n//g') == "$1" ]]; }
desk() { printf '[Look]\nStyle=%s\n' "$1" > ~/.config/halerc; play Look "$(cat "/scenes/looks/$1.json")"; }
until_ 20 see is "$(say Akış Activity)" button; sleep 2
rail=244; ((W < 1400)) && rail=76
mend >/dev/null
for one in "tan|strip left $rail" "ada|dock bottom 92, strip top 40" "pano|strip bottom 52"; do
    style=${one%%|*} want=${one#*|}
    desk "$style"
    check "$style: a strip in the wrong place is moved" grep -q mended <(mend); sleep 1
    script "panels().forEach(p => p.remove())" >/dev/null; sleep 1.5
    mend >/dev/null; sleep 2
    check "$style: a new layout has its panels" has "$want"
    check "$style: and is whole" grep -q whole <(mend)
    shot "$style"
done
