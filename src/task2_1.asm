%include "asm_io.inc"

segment .data
ask_name db "Enter your name: ", 0
msg1     db "Enter a number between 51 and 99: ", 0
welcome  db "Welcome to the program, ", 0
ending   db "!", 10, 0
bad_msg  db "Error. Number should be between 50 and 100", 10, 0

segment .bss
integer1 resd 1
name     resb 64

segment .text
        global asm_main
asm_main:
        pusha

        mov  eax, ask_name
        call print_string
        mov  ebx, 0
read_name:
        call read_char
        cmp  eax, 10
        je   name_done
        cmp  eax, -1
        je   name_done
        cmp  ebx, 63
        jge  read_name
        mov  [name + ebx], al
        inc  ebx
        jmp  read_name
name_done:
        mov  byte [name + ebx], 0

        mov  eax, msg1
        call print_string
        call read_int
        mov  [integer1], eax

        cmp  eax, 50
        jle  bad
        cmp  eax, 100
        jge  bad

        mov  ecx, eax
again:
        push ecx
        mov  eax, welcome
        call print_string
        mov  eax, name
        call print_string
        mov  eax, ending
        call print_string
        pop  ecx
        dec  ecx
        jnz  again
        jmp  done

bad:
        mov  eax, bad_msg
        call print_string
done:
        popa
        mov  eax, 0
        ret
