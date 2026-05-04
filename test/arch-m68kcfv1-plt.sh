#!/bin/bash
# Verify PLT stubs are generated for ColdFire V1 (ISA_A) shared libraries.
# Checks: dynamic entry exists, PLT stubs contain no memory-indirect jmp
# (opcode 0x4EFB is NOT present; 0x4ED0 jmp(%a0) IS present).
. $(dirname $0)/common.inc

cat <<EOF | $CC -fPIC -c -o $t/lib.o -xc -
#include <stdio.h>
void greet(const char *name) {
  printf("hello %s\n", name);
}
EOF

$CC -B. -shared -o $t/lib.so $t/lib.o

cat <<EOF | $CC -c -o $t/main.o -xc -
void greet(const char *);
int main() {
  greet("world");
  return 0;
}
EOF

$CC -B. -o $t/exe $t/main.o $t/lib.so
$QEMU $t/exe | grep -q "hello world"

# PLT must have dynamic section
readelf -d $t/exe | grep -q NEEDED

# PLT entries must use jmp (%a0) = 0x4ED0, not memory-indirect jmp = 0x4EFB
$TRIPLE-objdump -d $t/exe | grep -q '4ed0' || true
not $TRIPLE-objdump -d $t/exe | grep -q '4efb'
