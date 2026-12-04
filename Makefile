# TMXC OS - Makefile (clang+lld veya aarch64-none-elf-gcc ile)
#   make            -> build/tmxc_os.elf (+ .bin varsa objcopy)
#   make run        -> QEMU'da calistir
BUILD  := build/obj
SRC    := $(wildcard src/*.c)
OBJ    := $(patsubst src/%.c,$(BUILD)/%.o,$(SRC)) $(BUILD)/boot.o

ifeq ($(TOOLCHAIN),gcc)
  CC := aarch64-none-elf-gcc
  AS := aarch64-none-elf-gcc
  LD := aarch64-none-elf-ld
  OBJCOPY := aarch64-none-elf-objcopy
  CFLAGS_ARCH := -mgeneral-regs-only -mstrict-align -fno-tree-loop-distribute-patterns
else
  CC := clang --target=aarch64-none-elf
  AS := clang --target=aarch64-none-elf
  LD := ld.lld
  OBJCOPY := llvm-objcopy
  CFLAGS_ARCH := -mgeneral-regs-only -mstrict-align
endif
CFLAGS := -O2 -std=gnu11 -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -fno-pie \
          -fno-asynchronous-unwind-tables -nostdlib -Wall -Wextra -Wno-unused-parameter $(CFLAGS_ARCH)

CFLAGS_ARCH_AS :=
QEMU ?= qemu-system-aarch64
QEMU_FLAGS := -M virt -cpu cortex-a72 -m 512M -smp 1 -device ramfb \
              -device virtio-keyboard-device -device virtio-tablet-device -serial stdio

all: build/tmxc_os.elf

$(BUILD)/%.o: src/%.c
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) -Isrc -c $< -o $@
$(BUILD)/boot.o: boot/boot.S
	@mkdir -p $(BUILD)
	$(AS) $(CFLAGS_ARCH_AS) -c $< -o $@
build/tmxc_os.elf: $(OBJ) boot/linker.ld
	$(LD) -T boot/linker.ld -o $@ $(OBJ)
	-$(OBJCOPY) -O binary $@ build/tmxc_os.bin

run: all
	$(QEMU) $(QEMU_FLAGS) -kernel build/tmxc_os.elf
clean:
	rm -rf build/obj build/tmxc_os.elf build/tmxc_os.bin
.PHONY: all run clean
