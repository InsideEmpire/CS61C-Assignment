.globl argmax

.text
# =================================================================
# FUNCTION: Given a int vector, return the index of the largest
#	element. If there are multiple, return the one
#	with the smallest index.
# Arguments:
# 	a0 (int*) is the pointer to the start of the vector
#	a1 (int)  is the # of elements in the vector
# Returns:
#	a0 (int)  is the first index of the largest element
# Exceptions:
# - If the length of the vector is less than 1,
#   this function terminates the program with error code 77.
# =================================================================
argmax:

    # Prologue

loop_start:
    li t0,1
    blt a1,t0,error
    li t0,0 #index_max
    li t1,0 #counter
    li t2,0
    lw t3,0(a0)


loop_continue:
    li t2,4
    mul t2,t1,t2
    add t2,a0,t2
    lw t2,0(t2)
    bge t3,t2,jp
    mv t3,t2
    mv t0,t1
    jp:
    addi t1,t1,1
    beq t1,a1,loop_end
    j loop_continue

loop_end:
    
    # Epilogue
    mv a0,t0
    ret

error:
    li a1,77
    jal exit2
