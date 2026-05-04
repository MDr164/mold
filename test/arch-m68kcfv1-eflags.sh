#!/bin/bash
# Verify e_flags merging for ColdFire V1 objects.
#
# ISA_A_NODIV (0x01) + ISA_A (0x02) -> output should have ISA_A (0x02).
# Linking a ColdFire V1 object with an ISA_A+ or higher object must error.
. $(dirname $0)/common.inc

# Build two objects: one with ISA_A_NODIV, one with ISA_A.
# GCC maps -mcpu=5206e to ISA_A and -mcpu=5206 to ISA_A_NODIV (no hw divide).
test_cflags -mcpu=5206  || skip
test_cflags -mcpu=5206e || skip

cat <<EOF | $CC -mcpu=5206 -c -o $t/nodiv.o -xc -
int foo() { return 1; }
EOF

cat <<EOF | $CC -mcpu=5206e -c -o $t/isa_a.o -xc -
int bar() { return 2; }
int main() { return foo() + bar() - 3; }
EOF

# Linking two compatible ColdFire V1 objects must succeed.
$CC -B. -static -o $t/exe $t/nodiv.o $t/isa_a.o

# Output e_flags ISA field must be ISA_A (0x02), not ISA_A_NODIV (0x01).
flags=$(readelf -h $t/exe | grep Flags | awk '{print $2}')
echo "e_flags: $flags"
# The ISA field is in bits 3:0; check it is at least 0x02.
python3 -c "flags=int('$flags',16); assert (flags & 0xf) == 0x2, f'ISA field={flags:#x}'"

# Linking a ColdFire V2 (ISA_A+) object with a ColdFire V1 object must fail.
# -mcpu=528x emits ISA_A+ (EF_M68K_CF_ISA_A_PLUS = 0x03).
if $CC -mcpu=528x -c -o $t/isaaplus.o -xc - <<< 'int baz() { return 3; }' 2>/dev/null; then
  not $CC -B. -static -o $t/bad $t/isa_a.o $t/isaaplus.o 2>&1 | \
    grep -q "higher ISA level"
fi
