section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, rdi
    mov rcx, 99
    mov rbx, buffer
    mov rdi, 10

    cmp rax, 0
    jne .whileLoop

    jmp .endLoop

.whileLoop:
    cmp rax, 0
    je .endLoop

    xor rdx, rdx
    div rdi

    mov rsi, buffer
    add rsi, rcx
    add dl, '0'
    mov byte[rsi], dl

    sub rcx, 1
    jmp .whileLoop

.endLoop:
    mov rax, 1
    mov rdi, 1
    mov rsi, rbx
    add rsi, rcx
    add rsi, 1
    mov rdx, 99
    sub rdx, rcx

    syscall

    pop rcx
    pop rdx
    pop rsi
    pop rdi

    ret
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi

; from rsi to rdx
    mov rax, 1

    push rdi 
    push rsi
    push rdx
    push rcx
    mov rdi, 1
    mov rsi, from_str
    mov rdx, from_len
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rdx, 1
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, to_str
    mov rdx, to_len
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, rdx
    mov rdx, 1
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }

    ; rdi, rsi, rdx, rcx

    
    cmp rdi, 1
    je .base

    push rdi 
    push rsi
    push rdx
    push rcx
    sub rdi, 1
    mov r8, rdx
    mov rdx, rcx
    mov rcx, r8
    call hanoi
    pop rcx
    pop rdx
    pop rsi
    pop rdi


    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    call printNum
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    call printFromAndTo
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    sub rdi, 1
    mov r8, rsi
    mov rsi, rcx
    mov rcx, r8
    call hanoi
    pop rcx
    pop rdx
    pop rsi
    pop rdi

.label1:

    ret

.base:
    push rdi 
    push rsi
    push rdx
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    call printNum
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi 
    push rsi
    push rdx
    push rcx
    call printFromAndTo
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    jmp .label1


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')

    mov rax, 0
    mov rdi, 0
    mov rsi, input_buf
    mov rdx, 20
    syscall

    mov rsi, input_buf
    xor rax, rax       

.convert1:
    movzx rcx, byte [rsi]
    cmp rcx, 10           
    je .done1
    sub rcx, '0'          
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:

    mov rdi, rax
    mov rsi, a_rod
    mov rdx, b_rod
    mov rcx, c_rod

    cmp rdi, 0
    je .end

    call hanoi
.end:

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
