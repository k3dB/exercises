.text
.globl factors

// extern size_t factors(uint64_t *dest, uint64_t value);
factors:
    mov     x2, x0                // copy destination pointer
    mov     x0, #0                // count number of prime factors to return
    mov     x3, #2                // check for factors of two

.next_two:
    and     x4, x1, #1            // is two (still) a factor?
    cbnz    x4, .no_more_twos
    lsr     x1, x1, #1            // shift off the zero
    str     x3, [x2], #8          // store factor of two and advance pointer
    add     x0, x0, #1            // count factor of two
    cbz     x1, .no_more_twos
    b       .next_two

.no_more_twos:
    mov     x3, #3                // initial odd prime factor candidate

.next_candidate:
    cmp     x1, #1                // more candidates?
    beq     .done

    mul     x4, x3, x3            // check up to square root of remaining amount
    cmp     x4, x1
    bhi     .add_remaining

    udiv    x4, x1, x3            // is current number divisible by candidate?
    msub    x5, x4, x3, x1
    cbz     x5, .candidate

    add     x3, x3, #2            // next (odd) candidate to test
    b       .next_candidate

.candidate:
    str     x3, [x2], #8          // store prime factor and advance pointer
    add     x0, x0, #1            // count prime factor
    mov     x1, x4                // update value with division result
    b       .next_candidate       // same candidate can still be a factor

.add_remaining:
    str     x1, [x2]              // remaining amount is the only prime left
    add     x0, x0, #1

.done:
    ret
