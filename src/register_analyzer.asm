section .data
    ; 1A - General-Purpose Registers 
    value_a    dq  100
    value_b    dq  250
    value_c    dq  500
    byte_data  db  0x3A
    word_data  dw  0x1234
    
    ; 2B - Memory Addressing
    numbers    dq  10, 20, 30, 40, 50
    
    ; 4 - Bitwise Operation
    bit_a      db  0x3C 
    bit_b      db  0x0F 
    
section .bss
    indirect resq 1
    indexed  resq 1
    element1 resq 1
    element2 resq 1
    element4 resq 1
    
    flag_zf resq 1
    flag_cf resw 1
    flag_of resb 1
    
    and_result resb 1
    or_result resb 1
    xor_result resb 1
    not_result resb 1
    
section .text
global main
main:
    mov rbp, rsp; for correct debugging
    ; 1A Task1 - Register Assignment
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]
    
    ; 1A Task2 - Register Relationships
    mov rax, 0x123456789ABCDEF0
    mov al,  0x55
    mov ax,  0x1122
    mov eax, 0xAABBCCDD 
    
    ; 2A - Register and Immediate Addressing 
    mov rax, rbx
    mov rcx, 100     ;decimal
    mov rdx, 0x1234  ;hex
    
    ; 2B Task1 - Direct Memory Addressing
    mov rax, [numbers]  ;numbers[0]
    
    ; 2B Task2 - Register Indirect Addressing
    lea rbx, [numbers]  ;loads base address of array
    mov rax, [rbx]
    mov [indirect], rax 
    
    ; 2B Task3 - Based-Indexed Addressing 
    mov rcx, 3                ;index=3, element=4
    mov rax, [rbx + rcx*8]
    mov [indexed], rax
    
    ; 2B Task4 - Displacement and Indexed Addressing
    mov rcx, 1
    mov rax, [numbers + rcx*8]
    mov [element1], rax 
    
    mov rcx, 2
    mov rax, [numbers + rcx*8]
    mov [element2], rax
    
    mov rcx, 4
    mov rax, [numbers + rcx*8]
    mov [element4], rax

    ; 3A - Zero FLag
    mov rax, 25 
    sub rax, 25         ; 25 - 25 = 0 (zf = 1)
    mov [flag_zf], rax
    
    ; 3B and 3C - Carry Flag and Sign FLag
    mov ax, 3 
    sub ax, 5           ; 3 - 5 = -2 (cf = 1, sf = 1)
    mov [flag_cf], ax
    
    ; 3D - Overflow Flag
    mov al, 127 
    add al, 1           ; 127 + 1 = 0x80 (-128) (of = 1, sf = 1)
    mov [flag_of], al
    
    ; 4A - AND Operation
    mov al, [bit_a] 
    and al, [bit_b]          ;mask bits
    mov [and_result], al 
    
    ; 4B - OR Operation
    mov al, [bit_a] 
    or al, [bit_b]           ;combine bits
    mov [or_result], al 
    
    ; 4C - XOR Operation
    mov al, [bit_a] 
    xor al, [bit_b]          ;differing bits
    mov [xor_result], al 
    
    ; 4D - NOT Operation
    mov al, [bit_a] 
    not al                   ;invert bits
    mov [not_result], al 
    
    xor rax, rax             ;return 0
    
    ret
