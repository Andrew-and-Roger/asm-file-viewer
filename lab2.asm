JUMPS
.MODEL SMALL
.STACK 100h

.DATA
    filename    DB 'TEST.TXT', 0
    handle      DW ?
    buffer      DB 1024 DUP(?)
    bytes_read  DW ?
    err_msg     DB 'Error opening TEST.TXT!$'
    empty_msg   DB 'File TEST.TXT is empty!$'
    title_msg   DB ' File Viewer (Full Content) '
    next_msg    DB ' Press any key for next window... '
    end_msg     DB ' End of file. Press any key...    '

    WIN_TOP     EQU 3
    WIN_LEFT    EQU 8
    WIN_BOTTOM  EQU 21
    WIN_RIGHT   EQU 71

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; 1. Открытие файла для чтения
    MOV AH, 3Dh
    MOV AL, 0
    LEA DX, filename
    INT 21h
    JC  FILE_ERROR
    MOV handle, AX

    ; 2. Определение полного размера файла (функция 42h)
    MOV AH, 42h
    MOV AL, 2
    MOV BX, handle
    XOR CX, CX
    XOR DX, DX
    INT 21h                 ; DX:AX = размер файла в байтах

    ; Проверяем, не пустой ли файл (DX == 0 и AX == 0)
    OR  AX, DX
    JZ  FILE_EMPTY

    ; Возвращаем указатель в начало файла (AL = 0)
    MOV AH, 42h
    MOV AL, 0
    MOV BX, handle
    XOR CX, CX
    XOR DX, DX
    INT 21h

    ; Рисуем первое окно
    CALL DRAW_WINDOW

READ_CHUNK_LOOP:
    ; 3. Читаем очередную порцию данных (до 1024 байт)
    MOV AH, 3Fh
    MOV BX, handle
    MOV CX, 1024
    LEA DX, buffer
    INT 21h
    JC  CLOSE_AND_EXIT

    CMP AX, 0               ; Если прочитано 0 байт — достигнут конец файла
    JE  EOF_REACHED

    MOV CX, AX              ; CX = количество реально прочитанных байт в порции
    LEA SI, buffer

PRINT_CHUNK_LOOP:
    ; Устанавливаем курсор в текущую позицию (DH, DL)
    MOV AH, 02h
    MOV BH, 0
    INT 10h

    LODSB                   ; Читаем байт из буфера в AL

    CMP AL, 0Dh             ; Пропускаем возврат каретки (CR)
    JE  NEXT_CHAR
    CMP AL, 0Ah             ; Перевод строки (LF) -> новая строка
    JE  NEW_LINE

    ; Выводим символ в позицию курсора
    PUSH CX
    MOV AH, 0Ah
    MOV BH, 0
    MOV CX, 1
    INT 10h
    POP CX

    ; Сдвигаем столбец вправо и проверяем правую границу окна
    INC DL
    CMP DL, WIN_RIGHT - 2
    JBE NEXT_CHAR

NEW_LINE:
    MOV DL, WIN_LEFT + 2    ; Возврат к левому отступу
    INC DH                  ; Переход на строку ниже
    CMP DH, WIN_BOTTOM - 2  ; Дошли до нижней границы текста в окне?
    JBE NEXT_CHAR

    ; Если окно заполнено полностью — ждём клавишу и открываем следующее окно!
    PUSH CX
    PUSH SI
    LEA SI, next_msg
    CALL SHOW_STATUS
    MOV AH, 08h             ; Ждём нажатия клавиши для перехода к следующему окну
    INT 21h
    CALL DRAW_WINDOW        ; Перерисовываем новое чистое окно
    POP SI
    POP CX

NEXT_CHAR:
    LOOP PRINT_CHUNK_LOOP
    JMP READ_CHUNK_LOOP     ; Читаем следующую порцию из файла

EOF_REACHED:
    ; Весь файл выведен — пишем статус конца файла и ждём клавишу
    LEA SI, end_msg
    CALL SHOW_STATUS
    MOV AH, 08h
    INT 21h

CLOSE_AND_EXIT:
    MOV AH, 3Eh
    MOV BX, handle
    INT 21h

    ; Очищаем экран перед выходом в DOS
    MOV AX, 0600h
    MOV BH, 07h
    XOR CX, CX
    MOV DX, 184Fh
    INT 10h

    MOV AX, 4C00h
    INT 21h

FILE_EMPTY:
    MOV AH, 3Eh
    MOV BX, handle
    INT 21h
    MOV AH, 09h
    LEA DX, empty_msg
    INT 21h
    MOV AX, 4C00h
    INT 21h

FILE_ERROR:
    MOV AH, 09h
    LEA DX, err_msg
    INT 21h
    MOV AX, 4C01h
    INT 21h
MAIN ENDP

; --- Процедура отрисовки чистого синего окна и сброса координат текста ---
DRAW_WINDOW PROC
    ; Очистка всего экрана
    MOV AX, 0600h
    MOV BH, 07h
    XOR CX, CX
    MOV DX, 184Fh
    INT 10h

    ; Рисуем синее окно
    MOV AX, 0600h
    MOV BH, 1Fh
    MOV CH, WIN_TOP
    MOV CL, WIN_LEFT
    MOV DH, WIN_BOTTOM
    MOV DL, WIN_RIGHT
    INT 10h

    ; Выводим заголовок окна
    MOV AH, 02h
    MOV BH, 0
    MOV DH, WIN_TOP
    MOV DL, WIN_LEFT + 18
    INT 10h

    LEA SI, title_msg
    MOV CX, 28
PRINT_HDR:
    MOV AH, 0Eh
    LODSB
    INT 10h
    LOOP PRINT_HDR

    ; Начальные координаты текста внутри нового окна
    MOV DH, WIN_TOP + 2
    MOV DL, WIN_LEFT + 2
    RET
DRAW_WINDOW ENDP

; --- Процедура вывода подсказки в нижней строке окна (SI = адрес строки) ---
SHOW_STATUS PROC
    MOV AH, 02h
    MOV BH, 0
    MOV DH, WIN_BOTTOM
    MOV DL, WIN_LEFT + 15
    INT 10h

    MOV CX, 34
PRINT_ST:
    MOV AH, 0Eh
    LODSB
    INT 10h
    LOOP PRINT_ST
    RET
SHOW_STATUS ENDP

END MAIN
