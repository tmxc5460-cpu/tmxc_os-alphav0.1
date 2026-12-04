@echo off
cd /d "%~dp0"
if not exist build\tmxc_os.elf call build.bat || exit /b 1
set QEMU=qemu-system-aarch64
where qemu-system-aarch64 >nul 2>&1 || set QEMU="C:\Program Files\qemu\qemu-system-aarch64.exe"
%QEMU% -M virt -cpu cortex-a72 -m 512M -smp 1 -device ramfb -device virtio-keyboard-device -device virtio-tablet-device -serial stdio -kernel build\tmxc_os.elf
