#!/bin/bash
# Verify TLS-LE (local-exec) works for ColdFire V1.
# TP bias for m68k is 0x7000 (same as classic m68k).
. $(dirname $0)/common.inc

cat <<EOF | $CC -o $t/a.o -c -xc -
#include <stdio.h>
static _Thread_local int x = 42;
int main() {
  printf("%d\n", x);
  return 0;
}
EOF

$CC -B. -static -o $t/exe $t/a.o
$QEMU $t/exe | grep -q '^42$'
