#!/usr/bin/env bash
cd "$(dirname "$0")"
[ -f build/tmxc_os.elf ] || ./build.sh || exit 1
QEMU="${QEMU:-qemu-system-aarch64}"
exec "$QEMU" -M virt -cpu cortex-a72 -m 512M -smp 1 \
    -device ramfb \
    -device virtio-keyboard-device -device virtio-tablet-device \
    -serial stdio \
    -kernel build/tmxc_os.elf "$@"
