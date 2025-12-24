.section .data
sprompt: .asciz "Give an offset value to encode your lines of string: \n"
prompt_msg: .asciz "Type up to 5 strings, hit enter when you're done: \n"
ninp: .asciz "%d"
offset_val: .space 16
inpval: .space 50
input_buffer: .space 256
lines: .space 1280
count: .quad 0
format: .asciz "%s\n" 
output_buffer: .space 256

        .section .text
        
        .global main

main:  
    #Print prompt for offset value
    leaq sprompt(%rip), %rdi 
    xorq %rax, %rax
    call printf

   #Read offset value
    leaq offset_val(%rip), %rdi          #Load the address of the input buffer into %rdi
    mov $16, %rsi                        #Set the maximum number of characters to read
    movq stdin(%rip), %rdx               #Use stdin as the source for input
    xorq %rax, %rax                      #Clear rax for fgets
    call fgets                           

    #Convert string to integer 
    leaq offset_val(%rip), %rdi        #Load the address of the input buffer into %rdi
    call atoi                          #Call atoi to convert string to integer
    movl %eax, %r14d                   #Store the offset value in %r14d

    #Print prompt for user to enter lines
    leaq prompt_msg(%rip), %rdi         
    xorq %rax, %rax                     
    call printf                         

input_loop:
    leaq input_buffer(%rip), %rdi      #Load input buffer address
    movq $256, %rsi                    #Set buffer size
    movq stdin(%rip), %rdx             #Set stdin as source
    call fgets                         #Read line from stdin

    #Check if input is a blank line 
    cmpb $10, input_buffer(%rip)      #Check if only newline
    je print_lines                    #Print lines if it's a new line character
    cmpb $0, input_buffer(%rip)       #Check for null value
    je print_lines                    #Print lines if null

    #Store the line in our 'lines' array
    movq count(%rip), %rax            #Load line count
    imulq $256, %rax                  #Calculates offset
    leaq lines(%rip), %rdi            #Load lines array address into rdi
    addq %rax, %rdi                   #Move to correct line in lines array
    leaq input_buffer(%rip), %rsi     #Load input buffer address

    movl $255, %ecx                   #Loop counter, leave space for null terminator

#Copies lines entered by user 
copy_loop:
    movb (%rsi), %al                   #Load byte from source
    movb %al, (%rdi)                   #Store byte in destination
    incq %rsi                    #Increment source pointer
    incq %rdi                        #Increment destination pointer
    dec %ecx                       #Decrement counter
    jz done_copy                #If counter is 0, we're done
    cmpb $0, %al                 #Check if we've copied a null byte
    je done_copy                       #If null, we're done
    jmp copy_loop                      #Continue loop

done_copy:
    movb $0, (%rdi)                     #Null-terminate the copied string

    incq count(%rip)                     #Increment line count
    cmpq $5, count(%rip)                 #Check if 5 lines are read
    jl input_loop                        #If less than 5, loop back

print_lines:
    movq $0, %rbx              #Reset counter

print_loop:
    cmpq count(%rip), %rbx      #Compare with line count
    jge encrypt_loop         #Exit if all printed

    movq %rbx, %rax           #Move counter to rax
    imulq $256, %rax          #Calculate line offset
    leaq lines(%rip), %rdi    #Load lines array address
    addq %rax, %rdi           #Get line address
    movq %rdi, %rsi           #Moves the line address into rsi

    #Prints the line
    leaq format(%rip), %rdi                         #Format string
    xorq %rax, %rax                      
    call printf                    

    incq %rbx            #Increment line counter
    jmp print_loop       #Continue printing

#Encrypting string in lines array
encrypt_loop:
    movq $0, %rbx   #Reset counter for encryption
    xorq %r15, %r15             #Use r15 for line offset in encryption

encrypt_line_loop:
    cmpq count(%rip), %rbx       #Check if all lines encrypted
    jge exit             #If all lines encrypted, exit

    movq %rbx, %r15       #Line index to r15
    imulq $256, %r15                  #Calculate line offset
    leaq lines(%rip), %rsi             #Source string for encryption
    addq %r15, %rsi                     #Point to current line
    leaq output_buffer(%rip), %rdi       #Destination for encrypted string

encrypt_char_loop:
    movb (%rsi), %al           #Load character
    testb %al, %al             #Check if null terminator
    jz print_encrypted                #If null, encrypt the line

    #Check if character should be encoded, ascii values 32-126
    cmpb $32, %al
    jl skip_char
    cmpb $126, %al
    jg skip_char

    #Apply the offset value in r14
    movsbl %al, %eax  #Extend to 32-bit for arithmetic
    addl %r14d, %eax   #Add offset
    andl $0x7F, %eax              #Mask to ensure within ASCII range
    cmpl $127, %eax              #Check if we need to wrap around
    jle no_wrap
    subl $95, %eax         #Wrap around from 127 back to 32

no_wrap:
    # Check if the character is alphabetic and change lower case to upper and vice versa
    cmpb $'A', %al
    jl store_char
    cmpb $'Z', %al
    jle convert_case
    cmpb $'a', %al
    jl store_char
    cmpb $'z', %al
    jg store_char

convert_case:
    xorl $0x20, %eax       #Change letter casing 

store_char:
    movb %al, (%rdi)      #Store back the encrypted character

skip_char:
    incq %rsi               #Move to next character in source
    incq %rdi               #Move to next position in destination
    jmp encrypt_char_loop

print_encrypted:
    #Null terminate the encrypted string
    movb $0, (%rdi)

    #Print encrypted string
    leaq format(%rip), %rdi
    leaq output_buffer(%rip), %rsi
    xorq %rax, %rax
    call printf

    incq %rbx             #Increment line counter
    jmp encrypt_line_loop

exit:
    movq $60, %rax
    xorq %rdi, %rdi
    syscall
    