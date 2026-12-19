.globl classify

.text
classify:
    # =====================================
    # COMMAND LINE ARGUMENTS
    # =====================================
    # Args:
    #   a0 (int)    argc
    #   a1 (char**) argv
    #   a2 (int)    print_classification, if this is zero, 
    #               you should print the classification. Otherwise,
    #               this function should not print ANYTHING.
    # Returns:
    #   a0 (int)    Classification
    # Exceptions:
    # - If there are an incorrect number of command line args,
    #   this function terminates the program with exit code 89.
    # - If malloc fails, this function terminats the program with exit code 88.
    #
    # Usage:
    #   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>

    # Prologue
    li t0,5
    bne a0,t0,error_end_89

    addi sp,sp,-52
    sw ra,0(sp)
    sw s0,4(sp)
    sw s1,8(sp)
    sw s2,12(sp)
    sw s3,16(sp)
    sw s4,20(sp)
    sw s5,24(sp)
    sw s6,28(sp)
    sw s7,32(sp)
    sw s8,36(sp)
    sw s9,40(sp)
    sw s10,44(sp)
    sw s11,48(sp)

    lw s0,4(a1)
    lw s1,8(a1)
    lw s2,12(a1)
    lw s3,16(a1)
    mv s4,a2


	# =====================================
    # LOAD MATRICES
    # =====================================
    addi sp,sp,-24
    # Load pretrained m0
    mv a0,s0
    mv a1,sp
    addi a2,sp,4
    jal read_matrix
    mv s5,a0           # s5 : m0 pointer

    # Load pretrained m1
    mv a0,s1
    addi a1,sp,8
    addi a2,sp,12
    jal read_matrix
    mv s6,a0           # s6 : m1 pointer

    # Load input matrix
    mv a0,s2
    addi a1,sp,16
    addi a2,sp,20
    jal read_matrix
    mv s7,a0           # s7 : input_matrix pointer

    # sp: m0 -> 0,4
    # sp: m1 -> 8,12
    # sp: input -> 16,20



    # =====================================
    # RUN LAYERS
    # =====================================
    # 1. LINEAR LAYER:    m0 * input
    lw t0,0(sp)
    lw t1,20(sp)
    mul a0,t0,t1
    slli a0,a0,2
    jal malloc
    beqz a0,error_end_88
    mv a6,a0
    mv s9,a0           # s9 : tmp for hiden

    mv a0,s5
    lw a1,0(sp)
    lw a2,4(sp)
    mv a3,s7
    lw a4,16(sp)
    lw a5,20(sp)
    jal matmul

    mv a0,s9

    # 2. NONLINEAR LAYER: ReLU(m0 * input)
    lw t0,0(sp)
    lw t1,20(sp)
    mul a1,t0,t1
    jal relu            # relu : return None
    
    mv s8,s9            # s8 : ReLU

    # 3. LINEAR LAYER:    m1 * ReLU(m0 * input)
    lw t0,8(sp)
    lw t1,20(sp)
    mul a0,t0,t1
    slli a0,a0,2
    jal malloc
    beqz a0,error_end_88
    mv a6,a0
    mv s9,a0                # s9 : tmp for scores

    mv a0,s6
    lw a1,8(sp)
    lw a2,12(sp)
    mv a3,s8
    lw a4,0(sp)
    lw a5,20(sp)
    jal matmul
    
    mv s10,s9          # s10 : scores


    # =====================================
    # WRITE OUTPUT
    # =====================================
    # Write output matrix
    mv a0,s3
    mv a1,s10
    lw a2,8(sp)
    lw a3,20(sp)
    jal write_matrix
    

    # =====================================
    # CALCULATE CLASSIFICATION/LABEL
    # =====================================
    # Call argmax
    mv a0,s10
    lw t0,8(sp)
    lw t1,20(sp)
    mul a1,t0,t1
    jal argmax 

    mv s11,a0          # s11 : classification

    addi sp,sp,24     # free stack

    # Print classification
    bne s4,zero,jp
    mv a1,s11
    jal print_int
    # Print newline afterwards for clarity
    li a1,10
    jal print_char
    jp:

    # free malloced space
    mv a0,s5
    jal free
    mv a0,s6
    jal free
    mv a0,s7
    jal free
    mv a0,s8
    jal free
    mv a0,s10
    jal free

    mv a0,s11
    
    # Epilogue
    lw ra,0(sp)
    lw s0,4(sp)
    lw s1,8(sp)
    lw s2,12(sp)
    lw s3,16(sp)
    lw s4,20(sp)
    lw s5,24(sp)
    lw s6,28(sp)
    lw s7,32(sp)
    lw s8,36(sp)
    lw s9,40(sp)
    lw s10,44(sp)
    lw s11,48(sp)
    addi sp,sp,52

    ret

error_end_88:
    li a1,88
    jal exit2

error_end_89:
    li a1,89
    jal exit2
