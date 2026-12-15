.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
# 	a0 (int*) is the pointer to the array
#	a1 (int)  is the # of elements in the array
# Returns:
#	None
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 78.
# ==============================================================================
relu:
    # Prologue

loop_start:
    li t0,1
    blt a1,t0,error

    mv t0,a0
    li t1,0 ## t1: counter

loop_continue:
    li t2,4 ## t2: counter * 4 + p
    mul t2,t2,t1
    add t2,t0,t2
    lw a0,0(t2)

    bge a0,zero,jp
    sw zero,0(t2)
    jp:

    addi t1,t1,1
    beq t1,a1,loop_end
    j loop_continue

loop_end:
    # Epilogue
	ret

error:
li a1,78
jal exit2
