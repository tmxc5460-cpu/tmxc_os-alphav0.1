#!/usr/bin/env bash
# QEMU + SAHTE modem: SIM / Telefon uygulamasını gerçek donanım olmadan dene.
cd "$(dirname "$0")"
[ -f build/tmxc_os.elf ] || ./build.sh || exit 1
QEMU="${QEMU:-qemu-system-aarch64}"
python3 tools/fake_modem.py &
FM=$!
trap 'kill $FM 2>/dev/null' EXIT
"$QEMU" -M virt -cpu cortex-a72 -m 512M -smp 1 -device ramfb \
    -device virtio-keyboard-device -device virtio-tablet-device \
    -chardev socket,id=modem,host=127.0.0.1,port=5555,server=on,wait=off \
    -device virtio-serial-device -device virtconsole,chardev=modem \
    -serial stdio -kernel build/tmxc_os.elf "$@"
