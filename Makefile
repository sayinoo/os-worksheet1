all: src/task1 src/task1_2 src/task2_1 src/task2_2 src/task2_3

src/asm_io.o: src/asm_io.asm
	nasm -f elf -i src/ src/asm_io.asm -o src/asm_io.o

src/driver.o: src/driver.c
	gcc -m32 -c src/driver.c -o src/driver.o

src/task1: src/task1.asm src/asm_io.o src/driver.o
	nasm -f elf -i src/ src/task1.asm -o src/task1.o
	gcc -m32 src/driver.o src/asm_io.o src/task1.o -o src/task1

src/task1_2: src/task1_2.asm src/asm_io.o src/driver.o
	nasm -f elf -i src/ src/task1_2.asm -o src/task1_2.o
	gcc -m32 src/driver.o src/asm_io.o src/task1_2.o -o src/task1_2

src/task2_1: src/task2_1.asm src/asm_io.o src/driver.o
	nasm -f elf -i src/ src/task2_1.asm -o src/task2_1.o
	gcc -m32 src/driver.o src/asm_io.o src/task2_1.o -o src/task2_1

src/task2_2: src/task2_2.asm src/asm_io.o src/driver.o
	nasm -f elf -i src/ src/task2_2.asm -o src/task2_2.o
	gcc -m32 src/driver.o src/asm_io.o src/task2_2.o -o src/task2_2

src/task2_3: src/task2_3.asm src/asm_io.o src/driver.o
	nasm -f elf -i src/ src/task2_3.asm -o src/task2_3.o
	gcc -m32 src/driver.o src/asm_io.o src/task2_3.o -o src/task2_3

clean:
	rm -f src/*.o src/task1 src/task1_2 src/task2_1 src/task2_2 src/task2_3
