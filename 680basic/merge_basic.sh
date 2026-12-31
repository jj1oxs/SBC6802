#!/bin/sh
# Merge 680BASIC.S with basic_patch.s19 into one S-record file,
# basic_merged.s19, loadable in one go with PROM_MON (L, then J 0000).
# Downloads 680BASIC.S if it is not present. The BASIC itself is not
# part of this repository; see README for its origin.
set -eu

cd "$(dirname "$0")"

URL="http://www.retrotechnology.com/restore/680BASIC.S"

if [ ! -f 680BASIC.S ]; then
    echo "Downloading 680BASIC.S ..."
    if command -v curl >/dev/null 2>&1; then
        curl -fLO "$URL"
    elif command -v wget >/dev/null 2>&1; then
        wget "$URL"
    else
        echo "error: curl or wget required" >&2
        exit 1
    fi
fi

# BASIC first, then the patch. Comment lines, S0/S9 records and any
# echo on/off records in either file are removed; echo-off is put
# at the very start and echo-on at the very end, exactly once.
# Output is CRLF: PROM_MON needs CR to terminate each record.
{
    # S0 header record as preamble: gives the monitor time to
    # enter the load loop before the first data record. Comment
    # lines must not be used; the loader does not skip them
    # between records.
    echo 'S0030000FC'
    echo 'S10400F3FF09'
    grep '^S1' 680BASIC.S | grep -v '^S10400F3'
    grep '^S1' basic_patch.s19 | grep -v '^S10400F3'
    echo 'S10400F30008'
    echo 'S9030000FC'
} | sed 's/\r*$/\r/' > basic_merged.s19

echo "Done: basic_merged.s19"
echo "Load with PROM_MON L command, then J 0000."
