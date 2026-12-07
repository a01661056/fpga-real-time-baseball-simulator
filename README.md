# FPGA Real-Time Baseball Simulator

A single-player baseball simulator implemented in VHDL on the Intel DE10-Lite, with optical swing input, hardware VGA rendering, and UART telemetry for a Processing visualization.

![Baseball simulator demonstration with VGA scoreboard and optical swing gate](assets/physical-setup.jpg)

[Watch on YouTube](https://youtu.be/929npNA_GtU) · [Technical report (Spanish)](Technical%20Report%20Baseball%20Simulator.pdf) · [Original 31-state design](DLP%20SP%20States%20Description%2031%20States.pdf)

## Project Overview

A player interrupts a laser beam with a physical bat. The FPGA samples a photoresistor through the board's ADC, evaluates the swing against the current pitch window, and either advances the runners or records a strike, foul, or out. It renders a local scoreboard and sends game state to a second visualization over a serial link.

## Project Highlights

| Area | Implementation |
| --- | --- |
| Game controller | Moore-style state machine with 32 enumerated states in the checked-in VHDL |
| Display | 640 × 480 active pixels, nominal 60 Hz VGA |
| Input | ADC thresholding and a pulse hold for short beam interruptions |
| Telemetry | 9600-baud UART, validated by Arduino and translated to CSV for Processing |

The original design document covers 31 states. The checked-in source includes `s31` for an additional branch and encodes `s0` through `s31` on a five-bit output.

## My Contributions

- Designed and implemented the VHDL game controller, including the Moore state machine, pitch progression, swing timing, and outcome transitions.
- Developed the VGA timing and scoreboard renderer, FPGA UART transmitter, and top-level DE10-Lite integration.
- Co-developed the serial bridge that carries game-state data from the DE10-Lite to Processing.

## System Architecture

| Stage | Responsibility |
| --- | --- |
| Laser, photoresistor and ADC | Convert the optical interruption to a digital, active-low swing input |
| FPGA game logic | Advance pitches, base count, strikes, and game outcomes |
| FPGA graphics | Generate VGA sync and render the scoreboard from game state |
| UART bridge | Transmit packed game state, validate frames on Arduino, and forward CSV |
| Processing sketch | Render a PC-side animation driven by the received state |

## Technology Stack

| Area | Technologies |
| --- | --- |
| Digital design | Intel DE10-Lite, MAX 10, VHDL, Quartus Prime Lite, Platform Designer ADC IP |
| Input and display | Laser, photoresistor, 12-bit ADC channel, VGA |
| Serial bridge | FPGA UART, Arduino Uno R4 WiFi, Processing serial library |

## Technical Implementation

### Gameplay and clock domains

[`game_logic.vhd`](game_logic.vhd) implements state and timing logic for ready, pitch approach, swing evaluation, runner movement, and terminal outcomes. Outputs include current base, strike count, and win and game-over flags. The top level derives separate clocks for the game, VGA, and UART from the board clock. The ADC uses the board's 10 MHz input. A falling threshold crossing loads a one-million-cycle hold counter in [`swing_sensor.vhd`](swing_sensor.vhd), so a brief interruption remains visible to the slower game logic.

The top level directly connects game state to the renderer and UART. The sensor pulse hold addresses short-event visibility. The published top level has no explicit synchronizer or atomic multibit transfer at those crossings, so the source does not establish CDC sign-off.

### Rendering and telemetry

The VGA counters use an 800 × 525 total raster and a 25 MHz pixel clock, giving approximately 59.5 Hz with a 640 × 480 active area. [`vga_renderer.vhd`](vga_renderer.vhd) draws state-dependent scoreboard elements from pixel coordinates. The UART uses two sync bytes, `FF 0F`, followed by two payload bytes. The high nibble of the final byte carries the `A` marker. The remaining 12 bits encode state, base, strikes, win, and game over. The [Arduino bridge](arduino/arduino.ino) checks framing before emitting CSV to [Processing](juego/).

<table>
  <tr><th>Scoreboard and gameplay</th><th>Simulation evidence</th></tr>
  <tr>
    <td width="50%"><img src="assets/gameplay-display.jpg" alt="VGA scoreboard with a runner indicated on the base diamond"></td>
    <td width="50%"><img src="assets/game-logic-waveform.jpg" alt="Original game-logic waveform showing a simulated strikeout"></td>
  </tr>
</table>

## Build and Run

1. Open [`baseball_integration.qpf`](baseball_integration.qpf) with the DE10-Lite-compatible Quartus Prime Lite toolchain. The project records version 25.1std.0 and targets `10M50DAF484C7G`.
2. Compile the checked-in project. The QSF includes device assignments, VHDL sources, and the ADC QIP. Keep its paths relative to the project root.
3. Program the DE10-Lite and connect the VGA display and optical sensor using the documented wiring.
4. For the PC visualization, connect FPGA UART TX to the Arduino hardware UART with a common ground. Load the bridge and open the Processing sketch with its bundled data assets.

## Functional Validation

The original video and report show waveform simulations and physical plays including strikeout, flyout, foul, single, double, home run, and win/loss outcomes. The project report documents functional behavior. The VHDL sources were analyzed with NVC, and the game, VGA, clock-divider, and UART entities were elaborated. It does not report a measured input-to-display latency or hardware timing margin.

## Engineering Challenges and Trade-offs

A physical swing can be shorter than a game tick. The pulse hold makes the interruption observable while a longer level can span more than one tick. Separate rates fit VGA timing, serial transmission, and human interaction. A reusable implementation would synchronize single-bit crossings explicitly and transfer each multibit game snapshot coherently.

## Limitations and Future Work

The prototype is single-player and uses a fixed optical threshold. Improvements could include configurable threshold calibration, explicit CDC handling, and expanded game or multiplayer logic.

## Repository Guide

| Path | Contents |
| --- | --- |
| Root VHDL, QPF, and QSF | Game logic, sensor interface, timing, VGA, UART, and board project |
| [ADC](ADC/) | Generated Intel ADC IP required by the Quartus project |
| [arduino](arduino/), [juego](juego/) | Serial bridge and Processing visualization |
| [assets](assets/) | Cropped original demonstration and simulation evidence |

## Team and Attribution

- **Ricardo Morán Ávila** - VHDL game logic, VGA timing and scoreboard rendering, FPGA UART transmission, top-level DE10-Lite integration, and co-development of the serial bridge.
- **Joaquín Ruenes Hernández** - ADC and photoresistor implementation for swing detection, and clock changes.
- **Felipe Gutiérrez Herrera** - [Processing visualization and gameplay animations](juego/), and co-development of the serial bridge.

The team integrated and demonstrated the full system.
