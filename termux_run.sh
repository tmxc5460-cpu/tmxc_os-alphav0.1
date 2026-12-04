#!/usr/bin/env bash
# TMXC OS alfa - Termux (Android) üzerinde sanal makinede çalıştır.
#   ./termux_run.sh        -> normal
#   ./termux_run.sh sim    -> sahte modemle (SIM / Telefon uygulamasını dene)
# Ekran VNC ile gelir: bir VNC görüntüleyici uygulamasıyla  localhost:5900  adresine bağlanın.
cd "$(dirname "$0")"
need() { command -v "$1" >/dev/null 2>&1; }
if ! need qemu-system-aarch64; then
    pkg install -y qemu-system-aarch64-headless || pkg install -y qemu-system-aarch64 || { echo "QEMU kurulamadi: 'pkg search qemu' ile paket adini bulun"; exit 1; }
fi
need clang  || pkg install -y clang
need ld.lld || pkg install -y lld
need python || pkg install -y python
[ -f build/tmxc_os.elf ] || ./build.sh || exit 1
need termux-wake-lock && termux-wake-lock      # uygulama arka plana gidince uyumasin
ARGS=(-M virt -cpu cortex-a72 -m 512M -smp 1 -device ramfb
      -device virtio-keyboard-device -device virtio-tablet-device
      -display none -vnc 127.0.0.1:0 -serial stdio -kernel build/tmxc_os.elf)
if [ "$1" = "sim" ]; then
    python tools/fake_modem.py < /dev/null &
    ARGS+=(-chardev socket,id=modem,host=127.0.0.1,port=5555,server=on,wait=off -device virtio-serial-device -device virtconsole,chardev=modem)
fi
echo "=== VNC adresi: localhost:5900  (cikmak icin Ctrl+C) ==="
exec qemu-system-aarch64 "${ARGS[@]}"
