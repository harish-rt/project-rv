all : comp bin dump

comp: test.o
bin: test.bin
dump: test.dump

test.o: test.s link.ld
	@echo Compiling Assembly to Object
	@riscv32-unknown-elf-gcc -static -mcmodel=medany -fvisibility=hidden -nostdlib -nostartfiles test.s \
	-I../../../../vendor/google_riscv-dv/user_extension \
	-T link.ld -mno-strict-align -o test.o -march=rv32imcb -mabi=ilp32

test.bin: test.o
	@echo Object to Binary
	@riscv32-unknown-elf-objcopy -O binary test.o test.bin

test.dump: test.o
	@echo Deassembling the object file
	@riscv32-unknown-elf-objdump -D test.o > test.dump
