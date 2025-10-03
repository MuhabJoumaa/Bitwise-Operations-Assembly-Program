.386
.model flat, stdcall
option casemap :none

include windows.inc
include masm32.inc
include kernel32.inc
include user32.inc
includelib user32.lib
includelib masm32.lib
includelib kernel32.lib
include msvcrt.inc
includelib msvcrt.lib
include C:\masm32\macros\macros.asm

.data
    newline         db 13, 10, 0
    decimalFmt      db "%d", 0
    stringFmt       db "%s", 0
    prompt1         db "Enter the first binary number (8 bits):", 13, 10, 0
    prompt2         db "Enter the second binary number (8 bits):", 13, 10, 0
    resultMsg       db "The result is: %s", 0
    errorMsg        db "Error: Invalid binary input. Please enter up to 8 binary digits (0 and 1 only).", 13, 10, 0
    resultAfterConverting1 db 0
    resultAfterConverting2 db 0
    
.data?
    binResult       db 9 dup(?)
    binNumber1      db 9 dup(?)
    binNumber2      db 9 dup(?)
    tempStr         db 9 dup(?)

.code                                
start:
    first_bin_number_input:
        invoke crt_printf, addr prompt1
        invoke crt_scanf, addr stringFmt, addr binNumber1
        
    mov esi, offset binNumber1
    call binStrToBin
    cmp al, 0
    je error_exit
    mov [resultAfterConverting1], bl
    
    second_bin_number_input:
        invoke crt_printf, addr prompt2
        invoke crt_scanf, addr stringFmt, addr binNumber2
        
    mov esi, offset binNumber2
    call binStrToBin
    cmp al, 0
    je error_exit
    mov [resultAfterConverting2], bl
    
    ; Apply mask 10001010b to first number
    and [resultAfterConverting1], 10001010b
    
    ; Apply mask 10001010b to second number
    mov bl, [resultAfterConverting2]
    and bl, 10001010b
    
    ; Perform AND operation between masked values
    and bl, [resultAfterConverting1]
    
    ; Shift right by 3 positions
    shr bl, 3
    
    ; Perform NOT operation
    not bl
    
    call printBinaryResult
    invoke crt_printf, addr newline
    jmp program_exit
    
    error_exit:
        invoke crt_printf, addr errorMsg
        cmp esi, offset binNumber1
        je first_bin_number_input
        jmp second_bin_number_input
        
    program_exit:
        inkey "Press any key to continue..."
        invoke ExitProcess, 0

; Procedure: Convert binary string to binary byte value
; Input: ESI = pointer to binary string
; Output: AL = 1 if successful, 0 if invalid; BL = converted byte value
binStrToBin proc
    push esi
    push ecx
    push edi
    
    xor ecx, ecx
    xor bl, bl
    
    count_loop:
        mov al, [esi + ecx]
        cmp al, 0
        je count_done
        cmp al, '0'
        jb invalid_input
        cmp al, '1'
        ja invalid_input
        inc ecx
        cmp ecx, 8
        ja invalid_input
        jmp count_loop
        
    count_done:
        cmp ecx, 0
        je invalid_input
        
        ; Pad with leading zeros if needed
        mov edx, 8
        sub edx, ecx
        mov edi, offset tempStr
        push edi
        push ecx
        mov ecx, edx
        jcxz copy_original_str
        
        pad_zeros_at_MBS:
            mov byte ptr [edi], '0'
            inc edi
            loop pad_zeros_at_MBS
            
        copy_original_str:
            pop ecx
            copy_loop:
                mov al, [esi]
                mov [edi], al
                inc esi
                inc edi
                loop copy_loop
                
        start_converting:
            pop edi
            mov ecx, 8
            convert_loop:
                mov al, [edi]
                sub al, '0'
                shl bl, 1
                or bl, al
                inc edi
                loop convert_loop
                
        mov al, 1
        pop edi
        pop ecx
        pop esi
        ret
        
    invalid_input:
        mov al, 0
        pop edi
        pop ecx
        pop esi
        ret

binStrToBin endp

; Procedure: Print byte value as binary string
; Input: BL = byte value to print
printBinaryResult proc
    push ecx
    push edi
    
    mov ecx, 8
    mov edi, offset binResult
    
    print_loop:
        mov al, '0'
        test bl, 10000000b
        jz put_bit
        mov al, '1'
        
        put_bit:
            mov [edi], al
            shl bl, 1
            inc edi
        loop print_loop
        
    invoke crt_printf, addr resultMsg, addr binResult
    
    pop edi
    pop ecx
    ret

printBinaryResult endp

end start
