#!/bin/bash
# usage: generate.sh <dir> [seed]
set -euo pipefail
awk -v seed="${2:-$RANDOM}" 'BEGIN {
    srand(seed)
    split("mąka cukier jajka masło mleko drożdże rum", products, " ")
    for (i = 1; i <= 1000; i++)
        printf "%d,%s,%d,%d\n", i, products[int(rand() * 7) + 1], int(rand() * 20) + 1, int(rand() * 5000) + 99
}' > "$1/orders.csv"
vat=(5 8 23)
printf 'currency=PLN\nvat=%s\n' "${vat[$(( ${2:-$RANDOM} % 3 ))]}" > "$1/config.txt"
