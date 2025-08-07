# Snake Game in Assembly (x86 Real Mode)

This is a classic Snake Game developed entirely in x86 Assembly language using BIOS interrupts and direct video memory manipulation. It runs in real-mode DOS environments and demonstrates low-level programming concepts such as:

- Keyboard interrupt handling
- Screen drawing via video memory
- Snake movement and food logic
- Game loop timing and user input

---

## 📌 About the Project

This project was created as part of a college ASM/COAL (Computer Organization and Assembly Language) assignment to demonstrate understanding of interrupts, memory management, and basic game mechanics.

The game is built for x86 real-mode (DOSBox compatible) and does not use any external libraries. Everything from movement to screen rendering is done at the hardware level.

---

## 💻 Features

- Real-time snake movement
- Growing snake length on eating food
- Game over detection on collision
- Keyboard arrow key support

---

## ⚙️ How to Run

1. Open DOSBox or any x86-compatible emulator.
2. Assemble and link the code using:
   ```bash
   nasm -f bin snake.asm -o snake.com
