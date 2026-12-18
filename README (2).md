# FPGA LED Chaser with Selectable Patterns

A Verilog-based LED chaser design for the **EDGE Artix-7 FPGA development board**. The project generates three selectable LED patterns—**Ring**, **Ping-Pong**, and **KITT-style fading scanner**—using two slide switches. A clock-enable pulse controls the pattern update rate, while the KITT mode adds a fading/brightness effect.

> **Project status:** This README documents the design specification and the Vivado simulation screenshots supplied with the project. The final RTL source files and board constraints should be added to the repository before treating the project as a fully reproducible hardware build.

## Project at a glance

| Item | Description |
|---|---|
| Target board | EDGE Artix-7 FPGA development board |
| HDL | Verilog |
| FPGA clock | 50 MHz |
| Pattern update interval | 0.5 seconds (design target) |
| Pattern selection | Two slide switches, `sw[1:0]` |
| LED patterns | Ring, Ping-Pong, KITT-style fading scanner |
| Design concepts | Counters, shift-register logic, direction control, clock enable, PWM/brightness control |
| Development environment | Xilinx Vivado |

## 1. Objectives

- Design an LED chaser with three selectable operating patterns.
- Use two switches to select the required pattern.
- Generate a 0.5-second pattern-step enable from the 50 MHz board clock.
- Implement circular shifting for the Ring pattern.
- Implement forward and reverse movement for the Ping-Pong pattern.
- Create a KITT-inspired scanner with two illuminated LEDs and a fading effect.
- Simulate the operating modes and inspect the LED output waveforms in Vivado.

## 2. System overview

The two switch inputs select one of four operating modes. The clock-enable generator provides a periodic pulse so that the LED position changes at the required rate without creating a separate, internally divided clock. The selected pattern logic determines the LED output bus, which is connected to the FPGA LEDs.

```mermaid
flowchart TD
    A[50 MHz FPGA clock] --> B[Clock-enable generator]
    S[Two slide switches sw[1:0]] --> C[Pattern selection]
    B --> C
    C --> D{Selected mode}
    D -->|00| E[All LEDs OFF]
    D -->|01| F[Ring pattern]
    D -->|10| G[Ping-Pong pattern]
    D -->|11| H[KITT-style scanner and fading]
    E --> O[LED output bus]
    F --> O
    G --> O
    H --> O
```

## 3. Pattern selection

The project uses the two-bit switch input `sw[1:0]` to select the operating mode:

| `sw[1]` | `sw[0]` | Mode | Behaviour |
|:---:|:---:|---|---|
| 0 | 0 | OFF | All LED outputs are LOW. |
| 0 | 1 | Ring | The active LED circulates around the LED positions. |
| 1 | 0 | Ping-Pong | The active LED travels to one end, reverses, and travels back. |
| 1 | 1 | KITT | A KITT-inspired scanner moves back and forth with two LEDs illuminated and a fading effect. |

The switch table above follows the mode encoding in the project design notes. The screenshots label the combined switch signal as `sw[1:0]`.

## 4. LED pattern operation

### 4.1 Ring pattern (`01`)

The Ring pattern is based on circular shift-register behaviour. An active bit moves by one LED position on each clock-enable pulse. When it reaches the final position, it wraps around to the starting position instead of reversing direction.

Conceptual sequence for an eight-position ring (bit order shown from `LED7` to `LED0`):

```text
00000001 -> 00000010 -> 00000100 -> 00001000
         -> 00010000 -> 00100000 -> 01000000
         -> 10000000 -> 00000001 -> ...
```

This pattern demonstrates shift-register operation and feedback from the end of the sequence to its beginning.

### 4.2 Ping-Pong pattern (`10`)

The Ping-Pong pattern moves the active LED from one end of the LED array to the other. At each boundary, the direction reverses. Unlike the Ring pattern, the active bit does not wrap directly from the last position to the first.

Conceptual sequence for eight positions:

```text
00000001 -> 00000010 -> 00000100 -> 00001000
         -> 00010000 -> 00100000 -> 01000000
         -> 10000000 -> 01000000 -> 00100000
         -> 00010000 -> 00001000 -> 00000100
         -> 00000010 -> 00000001 -> ...
```

This pattern requires direction control and end-position detection.

### 4.3 KITT-style fading scanner (`11`)

The KITT mode is inspired by the moving scanner light associated with *Knight Rider*. It follows a back-and-forth scanning path similar to the Ping-Pong pattern, but the design notes specify **two LEDs glowing at a time** and a fading effect.

The brightness effect is intended to be produced using PWM (Pulse Width Modulation). PWM changes the fraction of each period for which an LED output is HIGH. Different duty-cycle values create different perceived brightness levels. The scanner sequence and brightness control together create the fading movement.

This mode demonstrates how sequential pattern generation can be combined with brightness control rather than using only a simple ON/OFF LED sequence.

## 5. Clock-enable generator

The EDGE Artix-7 board clock is 50 MHz. The design targets a 0.5-second interval between LED pattern steps.

Given:

- Clock frequency, \(f_{clk} = 50\,\text{MHz}\)
- Desired interval, \(T = 0.5\,\text{s}\)

Required number of clock cycles:

\[
N = f_{clk} \times T
  = 50,000,000 \times 0.5
  = 25,000,000
\]

The clock-enable counter therefore counts 25 million input-clock cycles and generates a one-clock-cycle enable pulse. The pattern registers update only when this enable pulse is asserted.

A 25-bit counter is sufficient because:

\[
2^{24} < 25,000,000 < 2^{25}
\]

Using a clock-enable pulse keeps the design on the original 50 MHz clock. It avoids using a counter output as a separate, internally generated clock.

## 6. PWM concept for the KITT effect

PWM controls the average energy delivered to an LED by varying its ON-time within a repeating period.

\[
\text{Duty cycle} = \frac{T_{ON}}{T_{PWM}} \times 100\%
\]

| Duty cycle | Ideal output behaviour |
|---:|---|
| 0% | LED OFF |
| 25% | Low brightness |
| 50% | Medium brightness |
| 75% | High brightness |
| 100% | LED continuously ON |

A PWM counter and a duty-cycle comparison can be used to generate the brightness-controlled output. The exact PWM resolution and frequency should be documented from the final `pwm_generator.v` implementation.

## 7. Simulation results

The following screenshots are the simulation captures supplied with the project. They show the switch selection and the `led[15:0]` output bus in the Vivado waveform viewer.

### Mode 00 — OFF

With both switch bits LOW, the LED output bus is zero and all LEDs remain OFF.

![OFF mode Vivado simulation](results/simulation_waveforms/01-off-mode.png)

### Mode 01 — Ring

The waveform shows the active bit moving through the LED output positions and wrapping around to the beginning of the sequence.

![Ring pattern Vivado simulation](results/simulation_waveforms/02-ring-pattern.png)

### Mode 10 — Ping-Pong

The active LED travels along the output positions and then reverses direction, producing the back-and-forth sequence.

![Ping-Pong pattern Vivado simulation](results/simulation_waveforms/03-ping-pong-pattern.png)

### Mode 11 — KITT-style fading scanner

The waveform shows the scanner moving in both directions. The design specification describes this mode as a two-LED scanner with a fading effect.

![KITT fading pattern Vivado simulation](results/simulation_waveforms/04-kitt-fading-pattern.png)

**Bus-width note:** The supplied waveform captures display `led[15:0]` (a 16-bit signal), while the written pattern example in the design notes describes an eight-position ring. The final top-module declaration and the actual board LED mapping should be treated as the source of truth for the implemented width. Update the conceptual sequences above if the final RTL uses a different number of LED positions.

## 8. Suggested RTL file organisation

The design can be organised into separate modules so that each function can be simulated and debugged independently:

```text
.
├── README.md
├── design/
│   ├── main.v
│   ├── clock_enable.v
│   ├── ring_counter.v
│   ├── ping_pong.v
│   ├── kitt_scanner.v
│   └── pwm_generator.v
├── simulation/
│   ├── tb_clock_enable.v
│   ├── tb_ring_counter.v
│   ├── tb_ping_pong.v
│   ├── tb_kitt_scanner.v
│   └── tb_main.v
├── constraints/
│   └── edge_artix7.xdc
└── results/
    └── simulation_waveforms/
        ├── 01-off-mode.png
        ├── 02-ring-pattern.png
        ├── 03-ping-pong-pattern.png
        └── 04-kitt-fading-pattern.png
```

This is a suggested repository layout. Add or rename files to match the actual Vivado project and RTL filenames.

## 9. Verification checklist

- [ ] Confirm reset places the design in a known state.
- [ ] Confirm `sw[1:0] = 00` turns all LEDs OFF.
- [ ] Confirm `sw[1:0] = 01` produces circular movement.
- [ ] Confirm `sw[1:0] = 10` reverses direction at both ends.
- [ ] Confirm `sw[1:0] = 11` produces the two-LED KITT-style scan and fading effect.
- [ ] Confirm the clock-enable pulse occurs at the intended 0.5-second interval in the hardware configuration.
- [ ] Check the actual LED and switch pin assignments against the EDGE Artix-7 board constraint documentation.
- [ ] Run synthesis, implementation and timing checks in Vivado.
- [ ] Verify the generated bitstream on the FPGA board.

## 10. Learning outcomes

This project provides practical experience with:

- Verilog modules, ports and module instantiation.
- Sequential logic and shift-register-based patterns.
- Circular shifting and bidirectional movement.
- Counter design and clock-enable generation.
- Switch-based mode selection.
- PWM and LED brightness control.
- Testbench-based simulation and waveform interpretation.
- FPGA synthesis, constraints and hardware verification.

## 11. Conclusion

The project combines three LED animation patterns in one switch-selectable FPGA design. The Ring pattern demonstrates circular shifting, the Ping-Pong pattern introduces direction control and boundary detection, and the KITT mode combines scanning movement with a fading brightness effect. The design uses a clock-enable approach to control the animation rate while retaining the FPGA's 50 MHz clock.

---

**Platform:** EDGE Artix-7 FPGA  
**Language:** Verilog HDL  
**Clock:** 50 MHz  
**Tool:** Xilinx Vivado  
**Project:** LED Chaser with Selectable Patterns
