#!/bin/bash
# usage: check.sh FOLDER JOBS       what can be checked anywhere, and the compiling where the headers of Qt and KDE are there
set -euo pipefail
cd "$(dirname "$0")/.."
bad=0
while read -r file; do
    lines=$(wc -l < "$file"); ((lines <= 500)) || { echo "$file has $lines lines, 500 are allowed" >&2; bad=1; }
done < <(find . -path ./build -prune -o -type f \( -name '*.cpp' -o -name '*.h' -o -name '*.qml' -o -name '*.js' -o -name '*.sh' \) -print)
while read -r file; do python3 -I -m json.tool "$file" > /dev/null || { echo "$file is no JSON" >&2; bad=1; }; done < <(find . -path ./build -prune -o -name '*.json' -print)
((bad == 0)) || exit 1

python3 -I tests/table.py settings

missing=
for name in ECM KDecoration3 KF6Auth KF6DBusAddons KF6KCMUtils KF6WindowSystem Qt6Quick Qt6QuickWidgets; do
    [[ -n $(find /usr/lib*/cmake /usr/lib/*/cmake /usr/share/{cmake,ECM} -maxdepth 1 -name "$name" -print -quit 2> /dev/null) ]] || missing+=" $name"
done
for name in c++ cmake ninja; do command -v "$name" > /dev/null || missing+=" $name"; done
if [[ $missing ]]; then
    echo "native: the headers of Qt and KDE are not here, the frame and the settings were NOT compiled and NOT tested. Missing:$missing"
    exit 0
fi
make build OUT="$1" JOBS="$2"
