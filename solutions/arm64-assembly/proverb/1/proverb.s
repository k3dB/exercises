.text
.globl recite

.macro copy_string
next_byte\@:
    ldrb    w3, [x2], #1           // Current source byte
    strb    w3, [x0], #1           // Store in buffer and advance buffer pointer
    cbnz    w3, next_byte\@
    sub     x0, x0, #1             // Back out of NUL byte in buffer pointer
.endm

// extern void recite(char *buffer, const char **strings);
recite:
    ldr     x2, [x1], #8           // Check first string
    cbz     x2, .done

    mov     x6, x2                 // Preserve address of first item
    mov     x4, x2                 // Set up initial current and next items
    ldr     x5, [x1], #8

.next:
    cbz     x5, .last              // Reached last item?
    adrp    x2, want               // Copy "For want..." phrase
    add     x2, x2, :lo12:want
    copy_string
    mov     x2, x4                 // Copy current item to buffer
    copy_string

    adrp    x2, the                // Copy article to buffer
    add     x2, x2, :lo12:the
    copy_string
    mov     x2, x5                 // Copy next item to buffer
    copy_string
    adrp    x2, lost               // Copy lost tag to buffer
    add     x2, x2, :lo12:lost
    copy_string

    mov     x4, x5                 // Prepare for next phrase
    ldr     x5, [x1], #8
    b       .next

.last:
    adrp    x2, all                // Copy last phrase to buffer
    add     x2, x2, :lo12:all
    copy_string
    mov     x2, x6                 // Copy first item to buffer
    copy_string

    mov     w3, #'.'               // End last phrase with a period
    strb    w3, [x0], #1
    mov     w3, #'\n'              // Append newline
    strb    w3, [x0], #1
    mov     w3, #0                 // Null-terminate
    strb    w3, [x0], #1

.done:
    ret

.section .rodata

// Assuming article "a" for all input variations.
want: .asciz "For want of a "
the:  .asciz " the "
lost: .asciz " was lost.\n"
all:  .asciz "And all for the want of a "
