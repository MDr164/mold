#!/bin/bash
# Static hello-world for ColdFire V1 (ISA_A).
# Verifies that a basic C program compiles, links, and executes via qemu-m68k.
. $(dirname $0)/common.inc

cat <<EOF | $CC -o $t/a.o -c -xc -
#include <stdio.h>
int main() {
  printf("Hello ColdFire V1\n");
  return 0;
}
EOF

$CC -B. -static -o $t/exe $t/a.o
$QEMU $t/exe | grep -q "Hello ColdFire V1"
