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

for name in KDecoration3 KF6KCMUtils Qt6Quick; do
    if ! ls -d /usr/lib*/cmake/$name /usr/lib/*/cmake/$name > /dev/null 2>&1 || ! command -v cmake ninja > /dev/null; then
        echo "native: the headers of Qt and KDE are not here, the frame and the settings were NOT compiled and NOT tested."
        exit 0
    fi
done
make build OUT="$1" JOBS="$2"
