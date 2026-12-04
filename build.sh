#!/usr/bin/env bash
# TMXC OS derleme betiği (Linux / macOS / Windows'ta Git Bash)
set -e
cd "$(dirname "$0")"
mkdir -p build/obj

if command -v clang >/dev/null 2>&1 && command -v ld.lld >/dev/null 2>&1; then
    CC="clang --target=aarch64-none-elf"; AS="$CC"; LD="ld.lld"; OBJCOPY="llvm-objcopy"
    EXTRA=""
elif command -v aarch64-none-elf-gcc >/dev/null 2>&1; then
    CC="aarch64-none-elf-gcc"; AS="$CC"; LD="aarch64-none-elf-ld"; OBJCOPY="aarch64-none-elf-objcopy"
    EXTRA="-fno-tree-loop-distribute-patterns"
elif command -v aarch64-linux-gnu-gcc >/dev/null 2>&1; then
    CC="aarch64-linux-gnu-gcc"; AS="$CC"; LD="aarch64-linux-gnu-ld"; OBJCOPY="aarch64-linux-gnu-objcopy"
    EXTRA="-fno-tree-loop-distribute-patterns"
else
    echo "HATA: aarch64 derleyicisi bulunamadi."
    echo "  Kurun: clang + lld   (veya)   aarch64-none-elf-gcc"
    exit 1
fi
echo "Derleyici: $CC"

CFLAGS="-O2 -std=gnu11 -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -fno-pie \
 -fno-asynchronous-unwind-tables -mgeneral-regs-only -mstrict-align -Wall -Wextra -Wno-unused-parameter $EXTRA -Isrc"

OBJS=""
for f in src/*.c; do
    o="build/obj/$(basename "${f%.c}").o"
    $CC $CFLAGS -c "$f" -o "$o"
    OBJS="$OBJS $o"
done
$AS -c boot/boot.S -o build/obj/boot.o
$LD -nostdlib -T boot/linker.ld -o build/tmxc_os.elf build/obj/boot.o $OBJS
$OBJCOPY -O binary build/tmxc_os.elf build/tmxc_os.bin 2>/dev/null || true
ls -l build/tmxc_os.elf
echo "Tamam: build/tmxc_os.elf  -> ./run.sh ile QEMU'da calistirin"
