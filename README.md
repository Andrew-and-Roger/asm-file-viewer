# DOS File Viewer (Assembly 8086)

Laboratory work on Assembly programming.

The program opens a text file `TEST.TXT`, determines its actual size, reads the content into a buffer, and displays the text in a blue window with a title in DOS text mode. It accounts for file size, line breaks, and window boundaries.

## Features

- Open file via DOS `INT 21h` (`AH=3Dh`)
- Determine exact file size via `LSEEK` (`INT 21h`, `AH=42h`, `AL=2`)
- Limit reading to buffer size (1024 bytes)
- Read data (`INT 21h`, `AH=3Fh`) and close file (`AH=3Eh`)
- Draw window via BIOS `INT 10h` (`AH=06h`, `02h`, `0Ah`/`0Eh`)
- Handle line breaks (`CR`/`LF`) and right/bottom window boundaries
- Wait for a key press before exit (`AH=08h`)

## Stack

- Assembly 8086 (TASM / TLINK)
- DOSBox

## How to run

1. Install DOSBox and TASM/TLINK.
2. Put `LAB2.ASM` and `TEST.TXT` in the same folder.
3. In DOSBox, navigate to the folder and run:

```bat
TASM LAB2.ASM
TLINK LAB2.OBJ
LAB2.EXE
![Result](image.png)
