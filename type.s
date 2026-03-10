.text
.p2align 2
.globl _main

_main:

    // Check argc
    cmp x0, #2
    bne error

    // Get filename (argv[1])
    ldr x0, [x1, #8]

    // open(filename, 0)
    mov x1, #0          // read only
    mov x16, #5         // syscall open
    svc #0x80

    // If open returned -1 → error
    cmp x0, #-1
    beq error

    // Save file descriptor
    mov x20, x0

    // Make 8 bytes of space
    sub sp, sp, #8

loop:

    // read(fd, sp, 1)
    mov x0, x20
    mov x1, sp
    mov x2, #1
    mov x16, #3         // syscall read
    svc #0x80

    cmp x0, #1
    beq write_char

    cmp x0, #0
    beq done

    b error

write_char:

    // write(1, sp, 1)
    mov x0, #1          // stdout
    mov x1, sp
    mov x2, #1
    mov x16, #4         // syscall write
    svc #0x80

    cmp x0, #1
    bne error

    b loop

done:
    add sp, sp, #8
    mov x0, #0
    ret

error:
    mov x0, #1
    ret
