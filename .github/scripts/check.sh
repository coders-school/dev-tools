#!/bin/bash
# usage: check.sh <original-binary> <solution-binary>
set -uo pipefail

ORIGINAL=$(realpath "$1")
SOLUTION=$(realpath "$2")
SCRIPTS=$(dirname "$(realpath "$0")")
LIMIT_OPENAT=12
LIMIT_READ=30
LIMIT_WRITE=30

work=$(mktemp -d)
mkdir "$work/expected" "$work/actual"
"$SCRIPTS/generate.sh" "$work/expected"
cp "$work/expected/orders.csv" "$work/expected/config.txt" "$work/actual/"
echo "poprzednie uruchomienie" > "$work/expected/app.log"
echo "poprzednie uruchomienie" > "$work/actual/app.log"

(cd "$work/expected" && "$ORIGINAL" > stdout.txt)
(cd "$work/actual" && strace -f -qq -o "$work/trace.txt" -e trace=openat,read,write "$SOLUTION" > stdout.txt)

failed=0
for file in stdout.txt app.log; do
    if diff -u "$work/expected/$file" "$work/actual/$file" > "$work/diff.txt"; then
        echo "✅ $file taki sam jak w oryginale"
    else
        echo "❌ $file różni się od oryginału:"
        head -n 20 "$work/diff.txt"
        failed=1
    fi
done

for entry in openat:$LIMIT_OPENAT read:$LIMIT_READ write:$LIMIT_WRITE; do
    name=${entry%%:*}
    limit=${entry##*:}
    calls=$(grep -cE "^[0-9]+ +$name\(" "$work/trace.txt")
    if (( calls <= limit )); then
        echo "✅ $name: $calls (limit $limit)"
    else
        echo "❌ $name: $calls (limit $limit)"
        failed=1
    fi
done

rm -rf "$work"
exit $failed
