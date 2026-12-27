; 32-bit C2 HD probe. Upload with -Mode32. Print the mode only on success.
bits 32
org 0x2000
    mov edx,0x3d0
    in al,dx
    and al,0xfc
    cmp al,0xb0
    jne fail
    mov edx,0x3d2
    in al,dx
    cmp al,0xc2
    jne fail
    mov edx,0x3d0
    mov al,4
    out dx,al
    mov edx,0x3d8
    mov ecx,4096
clear_wait:
    in al,dx
    test al,4
    jz cleared
    loop clear_wait
    jmp fail
cleared:
    mov edx,0x3d0
    mov al,6
    out dx,al
    mov edx,0x3d5
    mov al,0x4f
    out dx,al
    mov edx,0x3d2
    mov al,'H'
    out dx,al
    mov edx,0x3d3
    mov al,0
    out dx,al
    mov edx,0x3d8
    mov ecx,4096
sample_wait:
    in al,dx
    test al,8
    jnz sampled
    loop sample_wait
    jmp fail
sampled:
    mov edx,0x3d9
    in al,dx
    cmp al,'H'
    jne fail
    inc edx
    in al,dx
    cmp al,0x4f
    jne fail
    mov edx,0x3dc
    in al,dx
    cmp al,0xd1
    je hd
    cmp al,0xd2
    jne fail
    mov al,'2'
    jmp report
hd:
    mov al,'1'
report:
    mov edx,0x3f8
    out dx,al
    mov al,13
    out dx,al
    mov al,10
    out dx,al
    mov edx,0x3d0
    mov al,5
    out dx,al
    hlt
fail:
    ud2
