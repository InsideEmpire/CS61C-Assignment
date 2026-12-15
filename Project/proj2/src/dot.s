.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int vectors
# Arguments:
#   a0 (int*) is the pointer to the start of v0
#   a1 (int*) is the pointer to the start of v1
#   a2 (int)  is the length of the vectors
#   a3 (int)  is the stride of v0
#   a4 (int)  is the stride of v1
# Returns:
#   a0 (int)  is the dot product of v0 and v1
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 75.
# - If the stride of either vector is less than 1,
#   this function terminates the program with error code 76.
# =======================================================
dot:

    # Prologue
    addi t0,zero,1
    blt a2,t0,error75
    blt a3,t0,error76
    blt a4,t0,error76

loop_start:
    li t0,0 #sum
    li t1,0 #counter

loop_continue:
    slli t2,a3,2
    mul t2,t2,t1
    add t2,a0,t2
    lw t2,0(t2)
    slli t3,a4,2
    mul t3,t3,t1
    add t3,a1,t3
    lw t3,0(t3)
    
    mul t2,t2,t3
    add t0,t0,t2

    addi t1,t1,1
    beq t1,a2,loop_end
    j loop_continue

loop_end:
    # Epilogue
    mv a0,t0
    ret

error75:
li a1,75
jal exit2

error76:
li a1,76
jal exit2
