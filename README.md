# Chip's Team Baseball Game (DE10-Lite FPGA Project)

This project implements a single-player baseball game on the **Intel DE10-Lite** using **VHDL**.

## Demo Video
[Watch the full project videoreport on YouTube](https://youtu.be/929npNA_GtU)

## Technical Report
[Read the final technical report (PDF)](./Technical%20Report%20Baseball%20Simulator.pdf)

## State Design
[Read the 31-state game design document (PDF)](./DLP%20SP%20States%20Description%2031%20States.pdf)

The system combines:
- A hardware game FSM (`game_logic.vhd`)
- Laser/photoresistor swing detection (`swing_sensor.vhd` + ADC IP)
- VGA scoreboard rendering at **640x480 @ 60 Hz**
- UART telemetry to Arduino and Processing

## Main Features
- Real-time swing detection from a physical sensor
- Moore-style state machine for pitch timing, hit window, strikes, outs, and win/lose flow
- VGA scoreboard with bases, strikes, out indicator, team labels, and game status
- Serial data stream (FPGA -> Arduino -> Processing) for external animations/UI

## Repository Structure
- `baseball_integration.vhd`: Top-level integration (game logic + VGA + UART + sensor)
- `game_logic.vhd`: Core baseball FSM (`s0` to `s30`)
- `swing_sensor.vhd`: ADC-based thresholding and digital swing output
- `uart_tx.vhd`: UART transmitter with sync/payload framing
- `vga_sync.vhd`: VGA timing generator
- `vga_renderer.vhd`: Scoreboard graphics renderer
- `frequency.vhd`: Clock divider module
- `ADC/`: Quartus-generated ADC IP files
- `arduino/arduino.ino`: Arduino bridge/parser for UART frames
- `juego/`: Processing sketch and animation assets

## Hardware/Software Stack
- FPGA board: **DE10-Lite**
- HDL: **VHDL** (Quartus Prime)
- External sensor: photoresistor + laser beam (swing interruption)
- PC visualization: Processing (serial input)
- Optional bridge: Arduino Uno R4 WiFi (UART to USB)

## Build & Run (Quartus)
1. Open `baseball_integration.qpf` in Quartus.
2. Compile the project.
3. Program the DE10-Lite.
4. Connect:
   - VGA monitor
   - Swing sensor hardware
   - UART TX pin to Arduino RX (if using Processing pipeline)
5. Run Arduino sketch and Processing sketch for external UI.

## UART Data
The FPGA sends framed game data including:
- state
- current base
- strikes
- win flag
- game over flag

Arduino validates frames and forwards clean CSV data to Processing.

## Team
Final project by **Ricardo Moran Avila**, **Joaquin Ruenes Hernandez**, and **Felipe Gutierrez Herrera**.
