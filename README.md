# LED Chaser with Selectable Patterns (Verilog, Artix-7)

An LED chaser for the **EDGE Artix-7 FPGA board** that drives the 16 user LEDs in one of four patterns. Two slide switches choose the pattern: **Off**, **Ring**, **Ping-Pong**, or a **KITT scanner** with a fading effect.

- **Language:** Verilog
- **Tool:** Xilinx Vivado
- **Board:** EDGE Artix-7 (50 MHz on-board clock)
- **Top module:** `led_chaser_top`

---

## Features

- 4 patterns, selected live with 2 slide switches
- Each step is held for **0.5 s**, timed with a clock-enable pulse. The clock itself is not divided.
- Active-high reset on the centre push button
- Uses all 16 on-board LEDs

---

## Design Overview

### A. Clock Enable Generator
Each LED position stays lit for 0.5 s. At 50 MHz that means counting:

```
N = 50 MHz × 0.5 s = 25,000,000 clock cycles
```

The counter does not make a slower clock. It produces a **one-cycle enable pulse** every N cycles, and the whole design stays on the single 50 MHz clock. That is the recommended FPGA practice: it avoids derived clocks and the timing and clock-skew problems they cause.

### B. Pattern Selection (2-bit input)

| sw[1] (Sw1) | sw[0] (Sw2) | `sw[1:0]` | Pattern |
|:-----------:|:-----------:|:---------:|---------|
| 0 | 0 | 0 | OFF (all LEDs off) |
| 0 | 1 | 1 | Ring |
| 1 | 0 | 2 | Ping-Pong |
| 1 | 1 | 3 | KITT scanner (fading effect) |

### C. Pattern Generation
All patterns are built with shift-register logic and advance once per enable pulse.

- **Ring:** a single lit LED moves in one direction and wraps around at the end
  (`led[15] → led[14] → … → led[0] → led[15] → …`).
- **Ping-Pong:** a single lit LED moves to one end, reverses direction, and returns
  (`led[15] → … → led[0] → … → led[15]`).
- **KITT scanner:** the same back-and-forth motion as Ping-Pong, but two LEDs are lit at a time. The trailing LED gives the "Knight Rider" fading-tail look.

### D. Output
The selected pattern drives the 16 user LEDs, `led[15:0]`.

---

## I/O and Pin Assignments

| Signal | Direction | Pin(s) | Description |
|--------|-----------|--------|-------------|
| `clk` | in | N11 | 50 MHz system clock |
| `rst` | in | M14 | Centre push button, active high (pull-down) |
| `sw[0]` | in | L5 | Pattern select (Sw2) |
| `sw[1]` | in | L4 | Pattern select (Sw1) |
| `led[15:0]` | out | J3, H3, J1, K1, L3, L2, K3, K2, K5, P6, R7, R6, T5, R5, T10, T9 | User LEDs, `led[0]` (LSB) to `led[15]` (MSB) |

All I/O use `LVCMOS33`. The full constraints are in the `.xdc` file under `constrs_1`.

---

## Simulation Results

The testbench steps through all four switch settings. To keep the simulation short, a much smaller clock-enable count is used than on hardware, so each LED step takes nanoseconds here rather than 0.5 s.

### 1. `sw = 00`: OFF
Right after reset all LEDs stay off (`led = 0000`).

![OFF pattern](docs/waveforms/sim_off.png)

### 2. `sw = 01`: Ring
One LED moves down the row (`0400 → 0200 → … → 0001`), then wraps around to `8000` and keeps going.

![Ring pattern](docs/waveforms/sim_ring.png)

### 3. `sw = 10`: Ping-Pong
One LED sweeps from `led[15]` down to `led[0]`, bounces, and sweeps back up, which makes the V-shape in the waveform.

![Ping-Pong pattern](docs/waveforms/sim_pingpong.png)

### 4. `sw = 11`: KITT Scanner
Same bounce as Ping-Pong, but with two LEDs lit at once, so the moving dot has a trailing "fade".

![KITT scanner pattern](docs/waveforms/sim_kitt.png)

---

## How to Run

1. Clone this repository.
2. Open `Internship task1.xpr` in Vivado.
3. **Simulate:** Flow Navigator → *Run Simulation* → *Run Behavioral Simulation*.
4. **Hardware:** run *Generate Bitstream*, then use *Open Hardware Manager* → *Program Device* with the EDGE Artix-7 board connected.
5. Flip the two slide switches to change patterns. Press the centre button to reset.

---

## Repository Structure

```
├── Internship task1.xpr        # Vivado project file
├── Internship task1.srcs/
│   ├── sources_1/              # Verilog design sources
│   ├── sim_1/                  # Testbench
│   └── constrs_1/              # .xdc pin constraints
├── docs/waveforms/             # Simulation screenshots
└── README.md
```
