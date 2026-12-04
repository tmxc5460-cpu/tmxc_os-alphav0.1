@echo off
REM TMXC OS - Windows derleme betigi (LLVM: clang + ld.lld gerekir)
setlocal enabledelayedexpansion
cd /d "%~dp0"
if not exist build\obj mkdir build\obj
where clang >nul 2>&1 || (echo HATA: clang bulunamadi. LLVM kurun: https://github.com/llvm/llvm-project/releases & exit /b 1)
where ld.lld >nul 2>&1 || (echo HATA: ld.lld bulunamadi. LLVM ile birlikte gelir. & exit /b 1)
set CC=clang --target=aarch64-none-elf
set CFLAGS=-O2 -std=gnu11 -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -fno-pie -fno-asynchronous-unwind-tables -mgeneral-regs-only -mstrict-align -Wall -Wextra -Wno-unused-parameter -Isrc
set OBJS=
for %%f in (src\*.c) do (
    %CC% %CFLAGS% -c %%f -o build\obj\%%~nf.o || exit /b 1
    set OBJS=!OBJS! build\obj\%%~nf.o
)
%CC% -c boot\boot.S -o build\obj\boot.o || exit /b 1
ld.lld -nostdlib -T boot\linker.ld -o build\tmxc_os.elf build\obj\boot.o !OBJS! || exit /b 1
where llvm-objcopy >nul 2>&1 && llvm-objcopy -O binary build\tmxc_os.elf build\tmxc_os.bin
echo Tamam: build\tmxc_os.elf  -^> run.bat ile calistirin
