# UFCFWK-15-2 Operating Systems: Worksheet 1

Name: Zhansaya Mustafina

Student number: 25017599

All programs are written in 32-bit x86 assembly (NASM) and run on csctcloud.uwe.ac.uk.
Each program is started by a small C file, driver.c, which calls asm_main.
Input and output use the asm_io routines from the PC Assembly book (print_string,
print_int, read_int, read_char, print_nl).

Worksheet 2 is in a separate repo: https://github.com/sayinoo/os-worksheet2

## Repo layout

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;README.md  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Makefile  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;screenshots/&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;output screenshots used in this README  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;src/  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;asm_io.asm, asm_io.inc&nbsp;&nbsp;&nbsp;(provided on Blackboard)  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;driver.c&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;(from the worksheet)  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;task1.asm, task1_2.asm  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;task2_1.asm, task2_2.asm, task2_3.asm  

## How to build and run

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;make&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# builds every program  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;./src/task2_3&nbsp;&nbsp;&nbsp;# run any one of them  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;make clean&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# deletes the .o files and programs  

## Key ideas used in this worksheet

Before the tasks, here are the main ideas that every program relies on, in plain words.

- Registers are tiny storage boxes inside the CPU. The ones I use are EAX, EBX, ECX and EDX. They are very fast, but there are only a few of them, so values often have to be moved between registers and memory.
- EAX is special for the asm_io routines. print_int and print_string print whatever is in EAX, and read_int and read_char put what the user typed into EAX. So most of my code is about getting the right thing into EAX at the right time.
- Memory is where variables live. In the .data section I make variables that already have a value (like messages), and in the .bss section I reserve empty space (like the array or the name buffer).
- A label (like again: or bad:) is just a name for a place in the code, so a jump instruction knows where to go.
- There are no if statements or for loops in assembly. An if is made from cmp followed by a conditional jump, and a loop is made by jumping backwards to a label.
- The stack is a pile of values in memory. push puts a value on top and pop takes the top value off again. I use it to save a register before calling a function that might change it.
- driver.c calls asm_main. My code starts with pusha (save all registers) and ends with popa (restore them) and ret (go back to driver.c), so the C program can carry on normally afterwards.

## Task 1: Adding numbers in assembly

### task1.asm: add two fixed numbers

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, [integer1]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;add&nbsp;&nbsp;eax, [integer2]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;[result], eax  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call print_int  

The program adds two numbers stored in memory (integer1 and integer2) and prints the answer, 21.

- mov eax, [integer1] copies the value of integer1 from memory into the EAX register.
- add eax, [integer2] adds the value of integer2 to whatever is in EAX.
- mov [result], eax stores the answer back in memory, in result.
- call print_int prints the number in EAX. That's why the answer has to be in EAX.

Step by step: EAX starts with integer1's value, then integer2 is added to it, so EAX now holds the sum. The sum is saved into result so it is kept in memory, and then print_int shows it on the screen.

Brackets vs no brackets. integer1 on its own is the address, meaning where the variable lives in memory. [integer1] means "go to that address and get the value stored there". So mov eax, integer1 would load a memory address, not the number. A simple way to remember it: the name is the house address, and the square brackets mean "go inside the house and get what's there".

![task1 output](screenshots/task1_output.png)

The 21 appears right next to the shell prompt because the program never prints a newline. Adding call print_nl after print_int would fix it. Running ./task1; echo also makes it easier to see.

### task1_2.asm: add two numbers typed in by the user

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, msg1  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call print_string  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call read_int  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;[integer1], eax  

- mov eax, msg1 puts the address of the message in EAX.
- call print_string prints the message asking for a number.
- call read_int waits for the user to type a number, and puts it in EAX.
- mov [integer1], eax saves that number in the variable integer1.

The same four lines are repeated for the second number (stored in integer2), and then the program adds them the same way as task1.asm.

Here mov eax, msg1 has no brackets on purpose. print_string needs to know where the message starts in memory, so it needs the address, not the value.

The number is copied out of EAX because EAX gets reused straight away. The next print_string and read_int both overwrite it, so the first number would be lost if it stayed there.

![task1_2 output](screenshots/task1_2_output.png)

I tested 2 + 5 = 7 and 36 + 54 = 90. Trying a negative number is worth doing too, because read_int and add work with signed numbers, so the program should handle something like -4 + 10 = 6.

## Task 2: Loops and conditionals

### task2_1.asm: welcome message repeated N times (50 < N < 100)

What the program does from start to finish:
1. Ask for the user's name and store it.
2. Ask for a number N.
3. Check that N is more than 50 and less than 100. If not, print an error and stop.
4. Print "Welcome to the program, (name)!" N times.

Range check:

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, 50  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jle&nbsp;&nbsp;bad  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, 100  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jge&nbsp;&nbsp;bad  

cmp compares two values (it does a subtraction in the background and sets flags, but keeps no result). The jump after it acts on that comparison: jle jumps if the number was less than or equal to 50, and jge jumps if it was greater than or equal to 100. Either one sends the program to bad, which prints an error. So only 51 to 99 are valid, because the worksheet says strictly more than 50 and less than 100.

In plain words: cmp asks the question, and the jump acts on the answer. If neither jump happens, the program just carries on to the next line, which is the loop.

Loop:

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;ecx, eax  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;again:  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;push ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, welcome  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call print_string  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, name  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call print_string  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, ending  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call print_string  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;pop&nbsp;&nbsp;ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;dec&nbsp;&nbsp;ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jnz&nbsp;&nbsp;again  

ECX is the loop counter and starts at N. Each time round, the program prints the welcome message with the name, takes 1 off ECX (dec), and jumps back to again if ECX isn't zero yet (jnz = jump if not zero). So it prints exactly N times.

Example with N = 3: ECX starts at 3, prints once and becomes 2, prints again and becomes 1, prints again and becomes 0. Now ECX is zero, so jnz does not jump and the loop ends. That is 3 prints.

ECX is pushed onto the stack before the print_string calls and popped back after, because print_string is a function that can change registers. Saving ECX on the stack makes sure the counter isn't messed up.

![task2_1 tests](screenshots/task2_1_tests.png)
![task2_1 loop output](screenshots/task2_1_loop_output.png)
![task2_1 edge cases](screenshots/task2_1_edge_cases.png)

I tested numbers inside the range, numbers outside it, and the edge cases 50 and 100, which are both rejected because the range is strict. To check that 55 printed exactly 55 times without counting by hand, I ran echo 55 | ./task2_1 | grep -c Welcome, which counts the lines containing "Welcome" and printed 55. After adding the name part, I ran the same check with 51: printf "Zhansaya\n51\n" | ./src/task2_1 | grep -c Welcome printed 51.

![task2_1 name check](screenshots/task2_1_name_check.png)

The program also asks for the user's name first. It reads the name one character at a time with read_char and stores each character in a 64-byte buffer called name, until the user presses Enter (character 10). Then it adds a 0 on the end so print_string knows where the name stops:

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;ebx, 0  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;read_name:  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;call read_char  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, 10  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;je&nbsp;&nbsp;&nbsp;name_done  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, -1  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;je&nbsp;&nbsp;&nbsp;name_done  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;ebx, 63  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jge&nbsp;&nbsp;read_name  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;[name + ebx], al  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;inc&nbsp;&nbsp;ebx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jmp&nbsp;&nbsp;read_name  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;name_done:  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;byte [name + ebx], 0  

EBX counts how many letters have been stored. mov [name + ebx], al puts the letter (the low byte of EAX) into the next free slot. The check cmp ebx, 63 stops it writing past the end of the buffer if the name is too long, and -1 means the input ended. Inside the loop, the program prints "Welcome to the program, ", then the name, then "!".

Example with the name "Sam": the first read_char gives 'S', which goes into slot 0 and EBX becomes 1. Then 'a' goes into slot 1 and 'm' into slot 2, so EBX is 3. Then Enter (10) is read, so it jumps to name_done and puts a 0 into slot 3. The buffer now holds S, a, m, 0.

Why AL and not EAX: each letter is only 1 byte, and AL is the lowest byte of EAX. If I stored the whole EAX (4 bytes) it would write over the next 3 slots.

Why the 0 at the end: print_string keeps printing characters until it finds a 0 byte. Without it, it would carry on printing whatever is in memory after the name.

![task2_1 with name](screenshots/task2_1_name.png)

### task2_2.asm: fill an array with 1 to 100 and add it up

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;ecx, 0  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;fill:  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;inc&nbsp;&nbsp;eax  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;[array + ecx\*4], eax  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;inc&nbsp;&nbsp;ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;ecx, 100  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jl&nbsp;&nbsp;&nbsp;fill  

The array is 100 "boxes" of 4 bytes each (resd 100). ECX is the box number, from 0 to 99. Each time round, it puts ECX + 1 into box ECX, so box 0 holds 1, box 1 holds 2, and box 99 holds 100. It's ECX + 1 because the boxes start counting at 0 but the numbers start at 1.

It's ecx\*4 because each box is 4 bytes (a dword), so box number ECX starts 4 × ECX bytes after the start of the array. For example, box 2 starts 8 bytes after the start of the array.

The loop keeps going while ECX is less than 100 (jl means jump if less). When ECX reaches 100, all boxes 0 to 99 are filled and the loop stops.

The second loop starts ECX at 0 again and EBX at 0 (the running total). It does add ebx, [array + ecx\*4] for every box, then moves the total into EAX to print it. EBX holds the total.

In plain words: the first loop writes the numbers into the array, and the second loop reads them back out and adds them up, a bit like filling 100 boxes and then going along the row adding up what is inside each one.

![task2_2 output](screenshots/task2_2_output.png)

5050 is correct because the sum of 1 to n is n(n+1)/2, and 100 × 101 / 2 = 5050.

### task2_3.asm: sum a range chosen by the user

This program uses the same filled array as task2_2, but asks the user for a start and an end number, and only adds up the numbers in that range.

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, [start]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, 1  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jl&nbsp;&nbsp;&nbsp;bad  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, [finish]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, 100  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jg&nbsp;&nbsp;&nbsp;bad  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;eax, [start]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;eax, [finish]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jg&nbsp;&nbsp;&nbsp;bad  

This checks three things before adding anything:
1. The start isn't below 1. There's no box for 0 or negative numbers.
2. The end isn't above 100. The array only goes up to 100, so anything bigger would read memory past the end of the array.
3. The start isn't bigger than the end. A backwards range makes no sense, and the loop would run wrongly.

If any of the three checks fails, the program jumps to bad and prints "Invalid range" instead of a sum.

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;mov&nbsp;&nbsp;ecx, [start]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;dec&nbsp;&nbsp;ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;sum_loop:  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;add&nbsp;&nbsp;ebx, [array + ecx\*4]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;inc&nbsp;&nbsp;ecx  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cmp&nbsp;&nbsp;ecx, [finish]  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;jl&nbsp;&nbsp;&nbsp;sum_loop  

ECX starts at start - 1 because box numbers are one less than the number inside them (box 0 holds 1). So to start at the number start, you begin at box start - 1. The loop stops when ECX reaches finish. By then, the last box added was finish - 1, which holds the number finish.

Example with the range 3 to 5: ECX starts at 2 (box 2 holds 3), so EBX = 3. ECX becomes 3 (box 3 holds 4), so EBX = 7. ECX becomes 4 (box 4 holds 5), so EBX = 12. ECX becomes 5, which is not less than 5, so the loop stops. The answer is 3 + 4 + 5 = 12.

![task2_3 tests](screenshots/task2_3_tests.png)
![task2_3 more tests](screenshots/task2_3_more_tests.png)

Tests:
- normal ranges: 1 to 100 = 5050, 1 to 10 = 55
- a range of one number: 15 to 15 = 15
- invalid ranges: 50 to 30 and 50 to 20 both print "Invalid range"

## Task 3: Makefile

One rule from the Makefile:

&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;src/task1: src/task1.asm src/asm_io.o src/driver.o  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;nasm -f elf -i src/ src/task1.asm -o src/task1.o  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;gcc -m32 src/driver.o src/asm_io.o src/task1.o -o src/task1  

A rule has three parts:
- the target (before the colon): the file the rule makes, here the src/task1 program
- the prerequisites (after the colon): the files it needs. If any of them changed, make rebuilds the target.
- the recipe (the indented lines, which must start with a TAB): the commands that build it. Here, nasm assembles the .asm into a .o file, then gcc links it with driver.o and asm_io.o into a program. -i src/ tells nasm where to find asm_io.inc.

What the two commands mean:
- nasm -f elf turns my assembly code into an object file (.o), which is machine code that isn't a full program yet. elf is the 32-bit Linux object format.
- gcc -m32 links the three object files together (driver.o, asm_io.o and my task's .o) into one program that can be run. -m32 means 32-bit, to match the assembly.

The all rule is the first rule, so it's what runs when you just type make. Its prerequisites are all five programs, so it builds every one of them. make clean deletes all the .o files and programs so you can start fresh. Make is better than typing the commands each time because it's one word instead of lots of long commands, it can't be mistyped, and it only rebuilds what has changed.

How make decides what to rebuild: it compares the time each file was last changed. If task1.asm is newer than the task1 program, make knows the program is out of date and runs the recipe again. If nothing changed, it does nothing.

![make output](screenshots/task3_make_output.png)

The ld warnings about PIE / TEXTREL / GNU-stack are only warnings. The linker is saying the asm code wasn't built as "position independent" and doesn't mark its stack. That matters for security on a normal system, but the programs still link and run fine.

## Testing and problems I ran into

- nasm error "invalid combination of opcode and operands" (task2_1, line 38). Two leftover lines from an earlier attempt (cmp eax, and jle error) were still in the file. cmp eax, has nothing after the comma, so nasm couldn't understand it. Deleting the leftover lines fixed it. The gcc error that followed was just a knock-on effect, because no .o file had been made.

  ![error fixed](screenshots/task2_1_error_fixed.png)

- Curly quotes in task1.asm. I copied %include “asm_io.inc” from the slides with curly quotes, and nasm only accepts straight " quotes. I retyped them.
- Missing ret in task1.asm. Without ret, asm_main never returns to driver.c. I added ret at the end.
- Output appearing next to the prompt. There was no newline after the result (see Task 1).
- Makefile "missing separator" problem. Recipe lines must start with a real TAB, and pasting turned the tabs into spaces. I fixed it with sed -i 's/^[[:space:]]\+/\t/' Makefile.

How I tested in general: for every program I tried normal values, values right on the edge of what is allowed, and values that should be rejected. Where the output was long, I used grep -c to count lines instead of counting by hand.

## Reflection

This worksheet was my first time writing assembly, and the biggest thing I learned is how much a high-level language does for you. Something as simple as an if statement or a for loop has to be built by hand from cmp and jumps, and even printing a number means making sure it is in EAX first. The difference between an address and a value (integer1 vs [integer1]) confused me at first, but once I thought of the brackets as "go and get what is stored there" it made sense, and it came up again in every task after that.

The hardest parts for me were keeping track of what is in each register, especially remembering that calling a function can change them (which is why the loop pushes and pops ECX), and working with the array, where I had to remember that box numbers start at 0 and each box is 4 bytes. Reading the name one character at a time also showed me how strings really work underneath, as a row of bytes ending in a 0.

I also got more comfortable with the Linux terminal, git and make. A lot of my errors were small things like curly quotes, a missing ret, or tabs turning into spaces in the Makefile, and I learned to read the error message and the line number carefully instead of guessing.

Next time I would start earlier and write more of the code myself from the beginning, and add comments to my code as I go so I can remember what each part does.
