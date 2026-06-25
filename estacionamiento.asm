;*******************************************SISTEMA DE ESTACIONAMIENTO*******************************
ideal
dosseg
model small
stack 256

dataseg
msg1    db  'Ingrese tiempo de estacionamiento en minutos: ',13,10,0
msg2    db  'Tiempo: ',0
msg3    db  ' minutos',13,10,0
msg4    db  'Tarifa base (10 pesos): ',0
msg5    db  'Horas extra (5 pesos/hora): ',0
msg6    db  'Total a pagar: ',0
msg7    db  ' pesos',13,10,0

cad1    db  80 dup(?)   ;cadena entrada tiempo
resdec  db  80 dup(?)   ;resultado en cadena
tiempo  dw  ?           ;tiempo en minutos
tarifa_base dw 10       ;10 pesos base
tarifa_extra dw 5       ;5 pesos por hora extra
minutos_inc dw 60       ;60 minutos incluidos
horas_extra dw ?        ;horas extra calculadas
tarifa_calc dw ?        ;tarifa calculada
total_pago dw ?         ;total a pagar

codeseg
    extrn aputs: proc, agets:proc, aatoi:proc, vltcddc:proc

inicio:
    mov ax, @data
    mov ds, ax
    mov es, ax

    ;Mostrar mensaje inicial
    mov si, offset msg1
    call aputs
    
    ;Obtener tiempo de estacionamiento
    mov di, offset cad1
    call agets
    
    ;Convertir cadena a numero
    mov si, offset cad1
    call aatoi
    mov [tiempo], ax
    
    ;Mostrar tiempo ingresado
    mov si, offset msg2
    call aputs
    
    mov ax, [tiempo]
    mov bx, 10d
    mov di, offset resdec
    call reg_cad
    mov si, offset resdec
    call aputs
    
    mov si, offset msg3
    call aputs
    
    ;Calcular tarifa
    mov ax, [tiempo]
    
    ;Comparar si el tiempo es menor o igual a 60 minutos
    cmp ax, [minutos_inc]
    jle tarifa_minima
    
    ;Si es mayor a 60, calcular horas extra
    ;horas_extra = (tiempo - 60) / 60
    sub ax, [minutos_inc]
    mov bx, 60d
    xor dx, dx
    div bx
    
    ;Si hay residuo, sumar una hora extra
    cmp dx, 0
    je no_residuo
    inc ax
    
no_residuo:
    mov [horas_extra], ax
    
    ;Calcular tarifa de horas extra: horas_extra * 5
    mov ax, [horas_extra]
    mov bx, [tarifa_extra]
    mul bx
    mov [tarifa_calc], ax
    
    ;Total = tarifa_base + tarifa_calc
    mov ax, [tarifa_base]
    add ax, [tarifa_calc]
    mov [total_pago], ax
    
    jmp mostrar_resultado
    
tarifa_minima:
    ;Si es menor o igual a 60, cobra solo la tarifa base
    mov ax, [tarifa_base]
    mov [horas_extra], 0
    mov [tarifa_calc], 0
    mov [total_pago], ax
    
mostrar_resultado:
    ;Mostrar tarifa base
    mov si, offset msg4
    call aputs
    
    mov ax, [tarifa_base]
    mov bx, 10d
    mov di, offset resdec
    call reg_cad
    mov si, offset resdec
    call aputs
    
    mov si, offset msg7
    call aputs
    
    ;Mostrar horas extra y su costo
    mov si, offset msg5
    call aputs
    
    mov ax, [horas_extra]
    mov bx, 10d
    mov di, offset resdec
    call reg_cad
    mov si, offset resdec
    call aputs
    
    mov si, offset msg3  ;reutilizamos para " horas"
    ;Cambiar mensaje a " horas = "
    mov al, ' '
    mov ah, 0Eh
    int 10h
    mov al, 'h'
    mov ah, 0Eh
    int 10h
    mov al, 'o'
    mov ah, 0Eh
    int 10h
    mov al, 'r'
    mov ah, 0Eh
    int 10h
    mov al, 'a'
    mov ah, 0Eh
    int 10h
    mov al, 's'
    mov ah, 0Eh
    int 10h
    mov al, ' '
    mov ah, 0Eh
    int 10h
    mov al, '='
    mov ah, 0Eh
    int 10h
    mov al, ' '
    mov ah, 0Eh
    int 10h
    
    mov ax, [tarifa_calc]
    mov bx, 10d
    mov di, offset resdec
    call reg_cad
    mov si, offset resdec
    call aputs
    
    mov si, offset msg7
    call aputs
    
    ;Mostrar total a pagar
    mov si, offset msg6
    call aputs
    
    mov ax, [total_pago]
    mov bx, 10d
    mov di, offset resdec
    call reg_cad
    mov si, offset resdec
    call aputs
    
    mov si, offset msg7
    call aputs
    
salir:
    mov al, 0
    mov ah, 04Ch
    int 21h

;dato numerico a cadena
proc reg_cad
    push cx
    push dx
    push di
    push si
    cld
    
    mov bx, 10d
    xor cx, cx
    xor dx, dx
    
whi:
    div bx
    inc cx
    xchg ax, dx
    call vltcddc
    mov [byte si], al
    inc si
    cmp dx, 0
    je endwhi
    xchg dx, ax
    xor dx, dx
    jmp whi
    
endwhi:
    mov [byte di], 0
    
    pop si
    pop di
    pop dx
    pop cx
    ret
endp reg_cad

end inicio
