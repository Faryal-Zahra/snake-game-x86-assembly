;----------------------------------------------------
;Urwa Khalid 23L-2573
;Faryal Zahra 23L-2551
;----------------------------------------------------
;SNAKE GAME
;----------------------------------------------------

org 100h

start:
    mov ax, 0B800h
    mov es, ax

    mov byte [direction], 1
    call generate_food

    jmp main_loop_start

main_loop_start:
    call clscreen
    mov ax,0x04
    push ax
    mov ax,76   ; Right boundary (x max)
    push ax
    mov ax,23   ; Bottom boundary (y max)
    push ax
    mov ax,2
    push ax
    mov ax,2
    push ax
    call PrintRectangle
    call PrintText
	call PrintScore
    call get_input
    call clear_snake
    call move_snake
    call check_wall_collision
    call check_self_collision
    call check_food_collision
    call draw_snake
    call draw_food
    call delay
    jmp main_loop_start

; -------------------------------------------
;INPUT FUNCT TO READ KEY AND UPDATE DIRECTION
;---------------------------------------------

get_input:
    mov ah, 1
    int 16h
    jz no_key

    mov ah, 0
    int 16h

    cmp ah, 48h
    je up
    cmp ah, 50h
    je down
    cmp ah, 4Bh
    je left
    cmp ah, 4Dh
    je right
    jmp no_key

up:
    cmp byte [direction], 2  ;if going down, ignore
    je no_key
    mov byte [direction], 0
    jmp no_key
down:
    cmp byte [direction], 0   ;if going up, ignore
    je no_key
    mov byte [direction], 2
    jmp no_key
left:
    cmp byte [direction], 1   ;if going right, ignore
    je no_key
    mov byte [direction], 3
    jmp no_key
right:
    cmp byte [direction], 3   ;if going left, ignore
    je no_key
    mov byte [direction], 1

no_key:
    ret

; -----------------------------------
;FUNCTION FOR SNAKE MOVEMENT
;------------------------------------

move_snake:
    mov al, [snake_length]
    dec al
    mov si, ax

shift_loop:
    dec si
    mov al, [snake_x + si]         ; Load the x-coordinate of the current segment
    mov [snake_x + si + 1], al     ; Shift the x-coordinate to the next position
    mov al, [snake_y + si]          ; Load the y-coordinate of the current segment
    mov [snake_y + si + 1], al     ; Shift the y-coordinate to the next position
    cmp si, 0
    jne shift_loop

    mov al, [direction]
    cmp al, 0             ; Check if direction is up (0)
    jne check_right
    dec byte [snake_y]    ; Move the head up (decrease y-coordinate)
    jmp done
check_right:
    cmp al, 1             ; Check if direction is right (1)
    jne check_down
    inc byte [snake_x]    ; Move the head right (increase x-coordinate)
    jmp done
check_down: 
    cmp al, 2             ; Check if direction is down (2)
    jne check_left
    inc byte [snake_y]    ; Move the head down (increase y-coordinate)
    jmp done
check_left:
    cmp al, 3             ; Check if direction is left (3)
    jne done
    dec byte [snake_x]    ; Move the head left (decrease x-coordinate)
done:
    ret

; -----------------------------------
;FUNCTION IF HEAD REACHES THE FOOD
;------------------------------------

check_food_collision:

    mov al, [snake_x]
    cmp al, [food_x]
    jne no_eat
    mov al, [snake_y]
    cmp al, [food_y]
    jne no_eat

    call grow_snake
    call generate_food

    ; Increase score by 10
    mov ax, [score]
    add ax, 10
    mov [score], ax

    call PrintScore ;Print updated score

       
    mov   ax, 0x0A98      
    mov   cx, 30000      
    call  PlayTone
      

no_eat:
    ret
;--------------------------------------------------
;Function if snake eat food
;-------------------------------------------------
grow_snake:
    mov al, [snake_length]
    cmp al, 63                  ; Optional: max length check
    jae .done                     ; Skip if already at max

    dec al                        ; Get last segment index
    mov si, ax

    ; Copy last Y to new segment
    mov al, [snake_y + si]
    mov [snake_y + si + 1], al

    ; Copy last X to new segment
    mov al, [snake_x + si]
    mov [snake_x + si + 1], al

    ; Increment length
    inc byte [snake_length]

.done:
    ret


; -----------------------------------
;DRAWING SNAKE FUNCTION
;------------------------------------

draw_snake:
    mov si, 0
    mov al, [snake_length]
    xor ah, ah
    mov cx, ax

draw_loop:
    mov al, [snake_y + si]      ;Get Y-coordinate of segment i
    xor ah, ah
    mov bx, 160                ; 160 bytes per row
    mul bl                     ; AX = Y × 160 (row offset)
    mov bx, ax                 ; BX = base row offset
    mov al, [snake_x + si]     ; Get X-coordinate of segment i
    xor ah, ah                 
    shl ax, 1                  ; AX = X × 2 (column offset in bytes)
    add bx, ax                 ; Final offset = row_offset + col_offset
    mov di, bx                 ; DI = full screen memory offset

    mov al, 'O'
    mov ah, 0Ah
    mov word [es:di], ax

    inc si
    loop draw_loop
    ret

; ------------------------------------------
;CLEAR SNAKE FOR REMOVING PREVIOUS POSITION
;-------------------------------------------

clear_snake:
    mov si, 0
    mov al, [snake_length]
    xor ah, ah
    mov cx, ax

clear_loop:
    mov al, [snake_y + si]
    xor ah, ah
    mov bx, 160
    mul bl
    mov bx, ax
    mov al, [snake_x + si]
    xor ah, ah
    shl ax, 1
    add bx, ax
    mov di, bx

    mov word [es:di], 0720h
    inc si
    loop clear_loop
    ret

; -----------------------------------
;FUNCTION FOR FOOD PRINITNG
;------------------------------------

draw_food:
    mov al, [food_y]
    xor ah, ah
    mov si, 160           
    mul si                  ;AX = AX * 160 = food_y * 160
    mov di, ax              ; DI = offset for row
    mov al, [food_x]
    xor ah, ah  
    shl ax, 1                ;AX = food_x * 2 → each char is 2 bytes
    add di, ax               ; Final offset = row + col

    mov al, '*'            
    mov ah, 0Ch              ; Attribute byte (red on black)
    mov [es:di], ax
    ret

; -----------------------------------
;GENRATE FOOD FUNCTION
;------------------------------------
generate_food:
again:
    ; generate random food_x and food_y 
    mov ah, 00h
    int 1Ah       ;BIOS function) se system time ke tick count read hota hai:
	              ; DL aur DH mein system clock se values aati hain, jo randomly change hoti rehti hain.
                  ;Inko use karke hum pseudo-random number generate karte hain
    mov al, dl
    and al, 63    
    add al, 5      
    mov [food_x], al

    mov al, dh
    and al, 15
    add al, 5
    mov [food_y], al
    ; check with each segment
    mov cx, [snake_length]
    mov si, 0

check_loop:
    mov al, [snake_x + si]
    cmp al, [food_x]
    jne next

    mov al, [snake_y + si]
    cmp al, [food_y]
    je again     ; match found → regenerate

next:
    inc si
    loop check_loop

    ; no match found → accept this food location
    ret


; -----------------------------------
;DELAY FUNCTION FOR SPEED
;------------------------------------

delay:
    mov cx, 0FFFFh
    mov dx, 5
outer_loop:
    push cx
inner_loop:
    nop
    loop inner_loop
    pop cx
    dec dx
    jnz outer_loop
    ret

;-----------------------------------------
; PlayTone FUNCTION
;-----------------------------------------
PlayTone:
    in   al, 0x61
    or   al, 00000011b
    out  0x61, al

    mov  al, 10110110b    
    out  0x43, al
    mov  al, al          
    out  0x42, al
    mov  al, ah        
    out  0x42, al

WaitTone:
    loop WaitTone

    in   al, 0x61
    and  al, 11111100b
    out  0x61, al
    ret

; -----------------------------------
;CHECK FOR COLLISION WITH WALL
;------------------------------------

check_wall_collision:
    mov al, [snake_x]
    cmp al, 3       
    jb call_game_over

    cmp al, 75       
    ja call_game_over

    mov al, [snake_y]   
    cmp al, 3       
    jb call_game_over

    cmp al, 22       
    ja call_game_over
    ret


; -----------------------------------
;CHECK FOR COLLSION WITH SELF
;------------------------------------

check_self_collision:

    xor cx, cx
    mov cl, [snake_length]   
    cmp cx, 1               ; If length <= 1, collision is impossible
    jbe no_collision

    ; save head in DL:DH
    mov dl, [snake_x]
    mov dh, [snake_y]

    mov si, 1  
              
next_segment:

    mov al, [snake_x + si]
    cmp al, dl               ; compare current segment with head x
    jne next_check                        ;Is (snake_x[0], snake_y[0]) == (snake_x[1], snake_y[1]) 
                                          ;Is (snake_x[0], snake_y[0]) == (snake_x[2], snake_y[2]) 
    mov bl, [snake_y + si]  ; compare current segment with head y
    cmp bl, dh
    jne next_check

    ; only count valid segments
    cmp al, 0
    je next_check
    cmp bl, 0
    je next_check

    jmp call_game_over

next_check:
    inc si
    cmp si, cx               
    jb next_segment

no_collision:
    ret

call_game_over:
    call game_over
    ret

; -------------------------------------
;GAMEOVER DISPLAY AND WAIT FOR R/E KEY
;--------------------------------------

game_over:
    mov   ax, 0x0300      
    mov   cx, 20000       
    call  PlayTone

    mov si, gameover_msg   ; read address of gameover masg and print
    mov di, (12 * 160 + 30)
    mov cx, 9

print_over:
    mov al, [si]
    mov ah, 0x4F
    mov [es:di], ax
    inc si
    add di, 2
    loop print_over

    mov si, restart_msg   ;read address of restart masg and print
    mov di, (14 * 160 + 24)
    mov cx, 31

print_prompt:
    mov al, [si]
    mov ah, 0x1F
    mov [es:di], ax
    inc si
    add di, 2
    loop print_prompt

wait_key:    ;4. Wait for Key Press (R/r or E/e)
    mov ah, 0
    int 16h
    cmp al, 'R'
    je restart_game   ;  if user 'R' or 'r' press , to jmp game restart 
    cmp al, 'r'
    je restart_game
    cmp al, 'E'      ;if user 'E' or 'e' press , to jmp exit 
    call exit
    cmp al, 'e'  
    call exit
    jmp wait_key

; -----------------------------------
;RESTART GAME: reset game
;------------------------------------

restart_game:

    mov byte [snake_x], 40
    mov byte [snake_x+1], 39
    mov byte [snake_x+2], 38
    mov byte [snake_x+3], 37

    mov byte [snake_y], 12
    mov byte [snake_y+1], 12
    mov byte [snake_y+2], 12
    mov byte [snake_y+3], 12

    mov cx, 60  ; Clear indexes 4 to above max psoition
    mov si, 4

zero_tail:

    mov byte [snake_x + si], 0
    mov byte [snake_y + si], 0
    inc si
    loop zero_tail

    mov byte [snake_length], 4
    mov byte [direction], 1

    mov word [score], 0     

    call generate_food
    call main_loop_start
    ret

; -----------------------------------
;PRINT TEXT FUNCTION
;------------------------------------
PrintText:
    push ax
    push si
    push di
    push cx
    push dx
    push bx

    mov ax, 0xB800
    mov es, ax

    ; Print Title
    mov si, msg
    mov di, (2 * 80 + 30) * 2
    mov cx, 10

print_loop:

    mov al, [si]
    mov ah, 0x1E
    mov [es:di], ax
    inc si
    add di, 2
    loop print_loop
	
    pop bx
    pop dx
    pop cx
    pop di
    pop si
    pop ax
    ret
;---------------------------------------------------------

;Score Board Function
;--------------------------------------------------------
PrintScore:
    push ax
    push si
    push di
    push cx
    push dx
    push bx

   
    ; Convert score to ASCII and print
    mov ax, [score]
    mov bx, 10
    mov cx, 0

convert_score:

    xor dx, dx
    div bx
    push dx          ; Remainder is one digit (0-9)
    inc cx           ; Increase digit count
    test ax, ax      ; Check if AX == 0
    jnz convert_score

    ; Print "Score: "

    mov si, score_label
    mov di, (3 * 80 + 30) * 2
    mov bx, cx
    mov cx, 7

print_score_label:

    mov al, [si]
    mov ah, 0x1F         ; White on blue
    mov [es:di], ax
    inc si
    add di, 2
    loop print_score_label

   
print_digits:

    pop dx
    add dl, '0'     ; Convert number to ASCII digit
    mov al, dl          
    mov ah, 0x1F
    mov [es:di], ax
    add di, 2
    dec bx
    jnz print_digits

    pop bx
    pop dx
    pop cx
    pop di
    pop si
    pop ax
    ret




;-------------------------------------
; Function to print a rectangle
;-------------------------------------

PrintRectangle:
    push bp             
    mov bp, sp 
    push ax
    push es	
    push si            
    push di            
    push cx
    push dx 
    push bx


;  draw a horizontal top line 
mov ax, 0xB800   
mov es, ax       

mov al, 80       
mov bl, [bp+4]      
mul bl          
add ax, [bp+6]     
shl ax, 1        
mov di, ax      

mov cx, [bp+10]  ; cx = endX
sub cx,[bp+6]    ; cx = endX - startX
inc cx           ; cx = (endX - startX)+1  Width calculation
mov al, 196      
mov ah, [bp+12]       



h_draw_line:
    mov [es:di], ax   
    add di, 2         
    loop h_draw_line   

                  
;  to draw a horizontal bottom line
mov ax, 0xB800   
mov es, ax       

mov al, 80       
mov bl, [bp+8]            
mul bl          
add ax, [bp+6]        
shl ax, 1        
mov di, ax      

mov cx, [bp+10] 
sub cx,[bp+6]   
inc cx
mov al, 196      
mov ah, [bp+12]       



h2_draw_line:
    mov [es:di], ax   
    add di, 2         
    loop h2_draw_line   


;  draw the left vertical line
      
mov ax, 0xB800   
mov es, ax       

mov al, 80       
mov bl, [bp+4]       
mul bl          
add ax, [bp+6]  ; Left column        
shl ax, 1        
mov di, ax      

mov cx, [bp+8] ; cx = bottom Y
sub cx, [bp+4] ; Height = bottom - top
inc cx
mov al, 179    ; ASCII for vertical line '|'
mov ah, [bp+12]       

v_draw_line1:
    mov [es:di], ax   
    add di, 160        
    loop v_draw_line1   


; draw the right vertical line
mov ax, 0xB800   
mov es, ax       

mov al, 80       
mov bl, [bp+4]       
mul bl          
add ax, [bp+10]        
shl ax, 1        
mov di, ax      

mov cx, [bp+8] 
sub cx, [bp+4] 
inc cx
mov al, 179    
mov ah, [bp+12]       

v_draw_line2:
    mov [es:di], ax   
    add di, 160        
    loop v_draw_line2  

pop bx
pop dx
pop cx
pop di
pop si
pop es
pop ax
pop bp
ret 10


; -----------------------------------
; CLEAR SCREEN
;------------------------------------

clscreen:
    push bp
    mov bp, sp
    push ax
    push es
    push di

    mov ax, 0xB800
    mov es, ax
    mov di, 0

nextpos:
    mov word [es:di], 0x0720
    add di, 2
    cmp di, 4000
    jne nextpos

    pop di
    pop es
    pop ax
    pop bp
    ret

;-----------------------------------------
; Exit: Terminate program
;-----------------------------------------
exit:
    mov ax, 4C00h
    int 21h

; -----------------------------------
;DATA DEFINITION
;------------------------------------

msg db 'SNAKE GAME', 0

snake_x db 40, 39, 38, 37           ; Initial position of 4 segments
        times 60 db 0              ; Remaining 60 segments = 0

snake_y db 12, 12, 12, 12
        times 60 db 0

snake_length db 4                  ; Starting length

direction db 1
food_x db 10
food_y db 10
score dw 0
score_label db 'Score: ', 0
gameover_msg db 'GAME OVER'
restart_msg db 'Press R to Restart or E to Exit', 0
