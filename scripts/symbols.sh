#!/bin/sh
# Writes the list of foreign symbols in package.blood from what the code declares.
cd "$(dirname "$0")/.." || exit 1
names=$( { grep -ho '= "[A-Za-z_0-9]*";' win/*.blood | sed 's/= "//; s/";//'; grep -ho '@c_symbol("[a-z_]*")\|@c_fn("[a-z_]*")' win/*.blood ui/*.blood *.blood 2>/dev/null | sed 's/.*("//; s/")//'; echo '@indirect'; } | sort -u | sed 's/.*/"&"/' | paste -sd, | sed 's/,/, /g')
sed -i "s|symbols: \[.*\]|symbols: [$names]|" package.blood
