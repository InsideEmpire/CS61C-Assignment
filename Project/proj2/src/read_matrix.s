.globl read_matrix
.data
buf: .space 8

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
# - If malloc returns an error,
#   this function terminates the program with error code 88.
# - If you receive an fopen error or eof, 
#   this function terminates the program with error code 90.
# - If you receive an fread error or eof,
#   this function terminates the program with error code 91.
# - If you receive an fclose error or eof,
#   this function terminates the program with error code 92.
# ==============================================================================
read_matrix:

    # Prologue
    addi sp,sp,-20
    sw ra,0(sp)
    sw s0,4(sp)
    sw s1,8(sp)
    sw s2,12(sp)
    sw s3,16(sp)
    mv s0,a0    # s0 : filename_string *p  -> file_int
    mv s1,a1
    mv s2,a2

main_func:
    # 4 + 4 byte and malloc
    mv a1,s0
    li a2,0
    jal fopen
    bltz a0,error_end_90
    mv s0,a0

    mv a1,s0
    la a2,buf
    li a3,4
    jal fread
    li a3,4
    la a2,buf
    blt a0,a3,error_end_91
    lw t0,0(a2)
    sw t0,0(s1)

    mv a1, s0       # 文件句柄/描述符
    la a2, buf      # 缓冲区地址
    li a3, 4
    jal fread
    li a3, 4
    blt a0,a3,error_end_91
    la a2,buf
    lw t0,0(a2)
    sw t0,0(s2)

    # check rows and columns
    li t0,1
    lw t1,0(s1)
    lw t2,0(s2)
    blt t1,t0,error_end_88
    blt t2,t0,error_end_88
    mul t0,t1,t2
    slli a0,t0,2
    jal malloc
    beqz a0,error_end_88
    mv s3,a0 # s3 : retruned pointer


    # get the martrix
    lw t1,0(s1)
    lw t2,0(s2)
    mul t0,t1,t2
    slli t0,t0,2
    mv a1,s0
    mv a2,s3
    mv a3,t0
    jal fread
    lw t1,0(s1)
    lw t2,0(s2)
    mul t0,t1,t2
    slli t0,t0,2
    mv a3,t0
    blt a0,a3,error_end_91

    # fileclose
    mv a1,s0
    jal fclose
    bltz a0,error_end_92
    mv a0,s3

    # Epilogue
    lw ra,0(sp)
    lw s0,4(sp)
    lw s1,8(sp)
    lw s2,12(sp)
    lw s3,16(sp)
    addi sp,sp,20

    ret

error_end_88:
    li a1,88
    jal exit2

error_end_90:
    li a1,90
    jal exit2

error_end_91:
    li a1,91
    jal exit2

error_end_92:
    li a1,92
    jal exit2
