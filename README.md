# Digital-Phase-Locked-Loop-DPLL-Verilog-RTL-Modeling-Simulation

A fully digital Phase-Locked Loop written in **Verilog HDL** and verified through functional simulation in **Xilinx Vivado**. The design synchronizes a generated clock to a reference clock using a Phase/Frequency Detector, a Proportional-Integral digital loop filter, and a Numerically Controlled Oscillator.


## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Module Descriptions](#module-descriptions)
- [Design Parameters](#design-parameters)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Simulation Results](#simulation-results)
- [Capture and Lock Range](#capture-and-lock-range)
- [Limitations](#limitations)
- [Future Scope](#future-scope)
- [License](#license)

---

## Overview

A Digital Phase-Locked Loop (DPLL) is a closed-loop digital system that keeps the phase and frequency of an output clock aligned with a reference clock. DPLLs are widely used in clock generation, frequency synthesis, clock and data recovery, and digital communication systems.

This project implements a synthesizable, modular DPLL at the Register Transfer Level (RTL):

- Phase/Frequency Detector (PFD) that produces `UP` / `DOWN` error pulses
- PI (Proportional-Integral) digital loop filter that produces a 16-bit Frequency Control Word (FCW)
- 16-bit phase-accumulator NCO whose MSB is the output clock, fed back to the PFD

## Architecture

```
                 +-----------+   up/down   +----------------+    FCW    +-------+
 ref_clk ------> |    PFD    | ----------> | PI Loop Filter | --------> |  NCO  | ---> nco_clk
 (10 MHz)        +-----------+             |  (sys_clk)     |           |(sys_clk)|       |
                       ^                   +----------------+           +-------+        |
                       |                                                                 |
                       +----------------------- feedback (fb_clk) -----------------------+
```

- `sys_clk` (100 MHz) clocks the loop filter and the NCO.
- `ref_clk` (10 MHz) drives the PFD.
- `nco_clk` is looped back to the PFD as `fb_clk`.

## Module Descriptions

### 1. Phase/Frequency Detector (`digital_pfd`)

- The rising edge of `ref_clk` sets `up`; the rising edge of `fb_clk` sets `down`.
- An internal clear (`reset | (up & down)`) resets both outputs once both are high.
- `UP=1, DOWN=0`: reference leads feedback. `UP=0, DOWN=1`: feedback leads reference.
- Error signal passed to the filter: `e[n] = +1` (UP only), `-1` (DOWN only), `0` otherwise.

### 2. PI Digital Loop Filter (`pi_loop_filter`)

```
I[n]   = I[n-1] + KI * e[n]
C[n]   = KP * e[n] + I[n]
FCW[n] = FCW_BASE + C[n]        (clamped to 0 .. 65535)
```

### 3. Numerically Controlled Oscillator (`nco`)

```
P[n]    = (P[n-1] + FCW[n]) mod 2^16
nco_clk = P[15]                       (MSB of the phase accumulator)
f_NCO   = (FCW / 2^16) * f_sys
```

With `FCW_BASE = 5243` the NCO starts at about 8.00 MHz; an FCW of about 6554 gives 10 MHz.

### 4. Top Level (`dpll_top`)

Instantiates and connects the PFD, PI loop filter, and NCO. Exposes `up`, `down`, `fcw`, `nco_clk`, and `integral_out` for observation during simulation.

| Port | Direction | Width | Description |
|---|---|---|---|
| `sys_clk` | input | 1 | 100 MHz system clock |
| `ref_clk` | input | 1 | 10 MHz reference clock |
| `reset` | input | 1 | Active-high asynchronous reset |
| `up` | output | 1 | PFD UP pulse |
| `down` | output | 1 | PFD DOWN pulse |
| `fcw` | output | 16 | Frequency Control Word |
| `nco_clk` | output | 1 | Generated (feedback) clock |
| `integral_out` | output | 17 (signed) | Integral term of the PI filter |

## Design Parameters

| Parameter | Value |
|---|---|
| Simulation tool | Xilinx Vivado |
| System clock | 100 MHz (10 ns period) |
| Reference clock | 10 MHz (100 ns period) |
| Phase accumulator width | 16 bits |
| Base FCW | 5243 |
| Proportional gain (KP) | 2 |
| Integral gain (KI) | 1 |
| Reset duration | 100 ns |
| Simulation duration after reset | 200 µs |

## Repository Structure

> Adjust to match your actual repository layout.

```
.
├── src/
│   ├── pd.v            # digital_pfd
│   ├── Loopfilter.v    # pi_loop_filter
│   ├── NCO.v           # nco
│   └── dpll_top.v      # top-level integration
├── tb/
│   └── dpll_tb.v       # testbench
├── docs/
│   ├── MAJOR-1.pdf     # full project report
│   └── images/         # waveform and schematic screenshots
└── README.md
```

## Getting Started

### Prerequisites

- Xilinx Vivado (any version that supports behavioral simulation)

### Run the simulation

1. Clone the repository:
   ```bash
   git clone https://github.com/<your-username>/<your-repo>.git
   cd <your-repo>
   ```
2. Create a new RTL project in Vivado.
3. Add the files in `src/` as design sources and `tb/dpll_tb.v` as the simulation source.
4. Set `dpll_tb` as the simulation top module.
5. Run **Behavioral Simulation** for about 200 µs after reset.
6. Add `up`, `down`, `fcw`, `nco_clk`, and `integral_out` to the waveform window.

## Simulation Results

At the observation point of 93,775.500 ns (reset inactive):

| Signal | Value |
|---|---|
| FCW | `0x19BF` = 6591 |
| Integral output | `0x544` = 1348 |
| FCW check | 5243 + 1348 = 6591 (matches the waveform) |
| Estimated NCO frequency | 6591 / 65536 × 100 MHz ≈ 10.06 MHz |
| Offset from 10 MHz reference | about 57 kHz (about 0.57 %) |

The FCW varies continuously (for example `19BF`, `19CD`, `19C6`), showing that the PI filter keeps adjusting the NCO in response to the PFD pulses.

Figures from the report: final simulation waveform (Figure 2) and Vivado RTL schematic (Figure 3), in `docs/images/`.

## Capture and Lock Range

Measured NCO output for different reference frequencies:

| Reference | NCO output |
|---|---|
| 1 MHz | 0.82 MHz |
| 2 MHz | 2 MHz |
| 3.5 MHz | 3.4 MHz |
| 4 MHz | 4.1 MHz |
| 7 MHz | 7.14 MHz |
| 8 MHz | 8.3 MHz |
| 9 MHz | 9 MHz |
| 10 MHz | 10 MHz |
| 11 MHz | 11 MHz |
| 12 MHz | 11.11 MHz |
| 13 MHz | 12.5 MHz |

- **Capture range:** 9 MHz to 11 MHz (2 MHz wide)
- **Lock range:** 2 MHz to 11 MHz (9 MHz wide)

## Limitations

- Verification is limited to RTL functional simulation; the design has not been implemented on FPGA hardware.
- A single waveform observation is not enough to prove complete phase lock or to give an exact lock time.
- There is no lock-detect circuit, and the PI gains have not been tuned or optimized.

## Future Scope

1. Optimize KP / KI to improve loop response and reduce steady-state frequency error
2. Improve the PFD to reduce unwanted pulses at small phase differences
3. Higher-resolution NCO for finer frequency tuning
4. Add a lock-detection circuit
5. Synthesize and implement on an FPGA (resource usage and timing analysis)
6. Characterize acquisition time and steady-state error across reference and system clock frequencies
7. Programmable loop-filter parameters and improved clock-domain synchronization



See the full report in `docs/` for the complete reference list.

## License

Add a license (for example MIT) before publishing, or state that the project is for academic use only.
