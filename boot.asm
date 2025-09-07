; boot.asm

bits 16             ; Режим 16 бит (стандартный для загрузчиков)

org 0x7c00           ; BIOS загружает этот код по адресу 0x7c00


start:

  ; Отключаем прерывания, настраиваем сегменты

  cli

  mov ax, 0

  mov ds, ax

  mov es, ax

  mov ss, ax

  mov sp, 0x7c00

  sti


  ; Переходим в защищенный режим (32-битный)

  lgdt [gdt_descriptor]    ; Загружаем таблицу глобальных дескрипторов (GDT)

  mov eax, cr0

  or eax, 1

  mov cr0, eax

  jmp 0x08:protected_mode   ; Дальний прыжок для применения изменений


; GDT (Global Descriptor Table) - определяет области памяти

gdt_start:

  dq 0x0           ; Нулевой дескриптор

gdt_code:

  dw 0xffff          ; Лимит

  dw 0x0           ; База (младшая часть)

  db 0x0           ; База (средняя часть)

  db 10011010b        ; Флаги доступа: код, исполняемый, только для привилегированного уровня

  db 11001111b        ; Флаги и лимит (старшая часть)

  db 0x0           ; База (старшая часть)

gdt_data:

  dw 0xffff

  dw 0x0

  db 0x0

  db 10010010b        ; Флаги доступа: данные, для чтения/записи

  db 11001111b

  db 0x0

gdt_end:


gdt_descriptor:

  dw gdt_end - gdt_start - 1 ; Размер GDT

  dd gdt_start        ; Адрес GDT


bits 32             ; Теперь мы в 32-битном режиме!

protected_mode:

  ; Настраиваем сегменты данных

  mov ax, 0x10

  mov ds, ax

  mov ss, ax

  mov es, ax

  mov esp, 0x90000      ; Устанавливаем указатель стека


  ; Читаем ядро с диска (сектора 2 и далее) в память по адресу 0x10000

  mov ebx, 0x10000      ; Адрес, куда грузим ядро

  mov ecx, 2         ; Начинаем со 2-го сектора (после загрузчика)

  mov ah, 2          ; Читать сектора

  mov al, 10         ; Сколько секторов читать (зависит от размера ядра)

  call read_disk


  ; Передаем управление ядру

  jmp 0x08:0x10000


; Функция чтения с диска (упрощенная)

read_disk:

  mov dx, 0x1F2

  out dx, al         ; Количество секторов


  inc dx           ; 0x1F3

  mov al, cl

  out dx, al         ; Младший байт номера сектора


  inc dx           ; 0x1F4

  mov al, ch

  out dx, al         ; Старший байт номера сектора


  inc dx           ; 0x1F5

  mov al, 0

  out dx, al         ; Нулевой байт для LBA48


  inc dx           ; 0x1F6

  mov al, 0xE0        ; Режим LBA

  out dx, al


  inc dx           ; 0x1F7

  mov al, 0x20        ; Команда "читать"

  out dx, al


.wait:

  in al, dx

  test al, 8         ; Ждем, пока диск не будет готов

  jz .wait


  mov dx, 0x1F0

  mov ecx, 256

  rep insw          ; Читаем данные в память

  ret


; Заполняем оставшуюся часть сектора нулями и добавляем сигнатуру загрузчика

times 510 - ($ - $$) db 0

dw 0xaa55            ; Волшебная сигнатура
