#!/bin/sh
# Build prom_mon.hex for SBC6802.
# Downloads the original Altair 680B PROM monitor source, applies
# prom_mon.patch (ACIA $FC10/$FC11, NOTERM check disabled),
# assembles with libasm, and converts to Intel HEX.
#
# Usage: ./build_prom_mon.sh [27c256]
#   With no argument, prom_mon.hex is addressed $FF00-$FFFF.
#   With "27c256", prom_mon_27c256.hex is addressed $7F00-$7FFF
#   for burning into a 27C256.
set -eu

cd "$(dirname "$0")"

URL="https://www.swtpc.com/files/mholley/altair/prom_mon.txt"

for tool in patch asm; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "error: $tool not found" >&2
        exit 1
    }
done

if [ ! -f prom_mon.txt ]; then
    echo "Downloading prom_mon.txt ..."
    if command -v curl >/dev/null 2>&1; then
        curl -fLO "$URL"
    elif command -v wget >/dev/null 2>&1; then
        wget "$URL"
    else
        echo "error: curl or wget required" >&2
        exit 1
    fi
fi

cp prom_mon.txt prom_mon.asm
patch prom_mon.asm < prom_mon.patch

asm prom_mon.asm -l prom_mon.lst -o prom_mon.s19

if command -v srec_cat >/dev/null 2>&1; then
    srec_cat prom_mon.s19 -o prom_mon.hex -Intel
    if [ "${1:-}" = "27c256" ]; then
        srec_cat prom_mon.s19 -offset -0x8000 -o prom_mon_27c256.hex -Intel
    fi
elif command -v objcopy >/dev/null 2>&1; then
    objcopy -I srec -O ihex prom_mon.s19 prom_mon.hex
    if [ "${1:-}" = "27c256" ]; then
        echo "error: 27c256 offset needs srec_cat" >&2
        exit 1
    fi
else
    echo "error: srec_cat or objcopy required" >&2
    exit 1
fi

echo "Done: prom_mon.hex (\$FF00-\$FFFF)"
[ "${1:-}" = "27c256" ] && echo "Done: prom_mon_27c256.hex (\$7F00-\$7FFF)"

