.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
# 	d = matmul(m0, m1)
# Arguments:
# 	a0 (int*)  is the pointer to the start of m0 
#	a1 (int)   is the # of rows (height) of m0
#	a2 (int)   is the # of columns (width) of m0
#	a3 (int*)  is the pointer to the start of m1
# 	a4 (int)   is the # of rows (height) of m1
#	a5 (int)   is the # of columns (width) of m1
#	a6 (int*)  is the pointer to the the start of d
# Returns:
#	None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 72.
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 73.
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 74.
# =======================================================
matmul:

    # Error checks
    li t0,1
    blt a1,t0,error72
    blt a2,t0,error72
    blt a4,t0,error73
    blt a5,t0,error73
    bne a2,a4,error74

    # Prologue
    addi sp,sp,-28
    sw s0,0(sp)
    sw s1,4(sp)
    sw s2,8(sp)
    sw s3,12(sp)
    sw s4,16(sp)
    sw s5,20(sp)
    sw ra,24(sp)

    mv   s0, a0 
    mv   s1, a1 
    mv   s2, a2 # a2 = a4
    mv   s3, a3
    mv   s4, a5
    mv   s5, a6    

    li t1,0 # i
outer_loop_start:
    li t2,0 # j

inner_loop_start:

    slli t0,s2,2
    mul t0,t0,t1
    add a0,s0,t0
    slli t0,t2,2
    add a1,t0,s3
    mv a2,s2
    li a3,1
    mv a4,s4

    addi sp,sp,-8
    sw t1,4(sp)
    sw t2,0(sp)
    jal dot
    lw t1,4(sp)
    lw t2,0(sp)
    addi sp,sp,8

    slli t0,s4,2
    mul t0,t0,t1
    slli t3,t2,2
    add t0,t0,t3
    add t0,t0,s5
    sw a0,0(t0)

    addi t2,t2,1
    beq t2,s4,inner_loop_end
    j inner_loop_start
inner_loop_end:
    addi t1,t1,1
    beq t1,s1,outer_loop_end
    j outer_loop_start

outer_loop_end:


    # Epilogue
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    lw s4, 16(sp)
    lw s5, 20(sp)
    lw ra, 24(sp)
    addi sp, sp, 28
    ret

error72:
li a1,72
jal exit2

error73:
li a1,73
jal exit2

error74:
li a1,74
jal exit2
