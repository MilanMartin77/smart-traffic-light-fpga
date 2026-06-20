# 🚦 Smart Traffic Light System

An FPGA-based adaptive traffic light controller implemented in Verilog on the **Real Digital Boolean Board** (AMD/Xilinx Spartan-7, XC7S50). The system dynamically adjusts the green-light duration based on real-time vehicle count input from a 4x4 matrix keypad, and visualizes the active light state on an SSD1331 OLED display alongside dual 7-segment countdown/count displays.

![Status](https://img.shields.io/badge/status-complete-brightgreen)
![Platform](https://img.shields.io/badge/platform-Boolean%20Board%20(Spartan--7)-blue)
![Language](https://img.shields.io/badge/HDL-Verilog-orange)
![Tool](https://img.shields.io/badge/tool-Vivado-red)

---

## 📖 Overview

Traditional traffic lights run on fixed timers regardless of actual traffic volume, which wastes green time at light intersections and causes congestion at busy ones. This project implements a simple adaptive scheme in hardware:

- A 4x4 keypad lets a user enter a simulated **vehicle count** at an intersection.
- The vehicle count is sampled at the moment the light transitions from **YELLOW → GREEN**.
- If the count exceeds a threshold (5 vehicles), the **GREEN phase is extended** (31s instead of 24s), giving more vehicles time to pass.
- The current light state and countdown timer are displayed on an **SSD1331 96x64 RGB OLED** and **dual 7-segment displays**.

| Phase  | Duration            |
|--------|----------------------|
| RED    | 16 s (fixed)         |
| YELLOW | 11 s (fixed)         |
| GREEN  | 24 s (≤5 vehicles) or 31 s (>5 vehicles) |

---

## 🎥 Demo

**Working setup:**

![Full hardware setup](docs/images/full_setup.png)

*Keypad (left) for vehicle count entry, Boolean Board (center) running the FSM and driving the 7-segment timer/count displays, SSD1331 OLED module (right) showing the active traffic light state.*

**Video:** [Watch the demo](docs/videos/demo.mp4)

---

## 🧱 System Architecture

```
                         ┌──────────────────────┐
   4x4 Keypad ─────────► │   keypad_scanner      │
   (row/col)             └──────────┬───────────┘
                                     │ key, key_valid
                                     ▼
                          ┌──────────────────────┐
                          │  Vehicle Count Reg     │
                          └──────────┬───────────┘
                                     │ vehicle_count
                                     ▼
                          ┌──────────────────────┐
                          │ traffic_light_fsm_     │
                          │ dynamic (RED/YEL/GRN)  │
                          └────┬────────────┬─────┘
                  light_state  │            │ time_left
                               ▼            ▼
                   ┌───────────────┐  ┌──────────────────────┐
                   │ traffic_light_ │  │ sevenseg_timer_mux    │
                   │ pixel_rom      │  │ (countdown display)   │
                   └───────┬───────┘  └──────────────────────┘
                           │ rgb_pixel
                           ▼
                ┌─────────────────────┐
                │ SSD1331 draw FSM +   │
                │ ssd1331_init +       │
                │ spi_master           │
                └──────────┬──────────┘
                           ▼
                    SSD1331 OLED (SPI)

## 📂 Repository Structure

```
smart-traffic-light/
├── rtl/                          # All synthesizable Verilog source modules
│   ├── oled_traffic_light.v      # Top-level module
│   ├── traffic_light_fsm_dynamic.v
│   ├── keypad_scanner.v
│   ├── clk_divider.v
│   ├── sevenseg_timer_mux.v
│   ├── decoder.v
│   ├── traffic_light_pixel_rom.v
│   ├── ssd1331_init.v
│   ├── spi_master.v
│   └── README.md                 # Per-module documentation
├── constraints/
│   └── boolean_board_constraints.xdc  # Pin mapping for the Boolean Board
├── sim/
│   ├── tb_traffic_light_fsm.v    # Testbench for the FSM
│   └── README.md
├── vivado/
│   └── README.md                 # Vivado project setup + programming instructions
├── docs/
│   ├── images/                   # Photos of the working setup
│   ├── videos/                   # Demo video 
├── LICENSE
└── README.md                    
```

---

## 🔌 Hardware Requirements

- **Real Digital Boolean Board** (AMD/Xilinx Spartan-7 XC7S50)
- **SSD1331** 96×64 RGB OLED display (SPI interface)
- **4×4 matrix keypad**
- **2× 7-segment displays** (or equivalent multiplexed 4-digit + 1-digit modules) — driven externally via the board's expansion headers
- Jumper wires / Pmod-style breakout as needed

> Pin assignments in `constraints/boolean_board_constraints.xdc` are a starting template — update them to match your physical wiring before building. The Boolean Board's two 30-pin expansion connectors can each drive two Pmod-style modules.

---

## 🛠️ Getting Started

### 1. Build and program the bitstream (Vivado)
See [`vivado/README.md`](vivado/README.md) for full setup instructions: creating the project, adding sources, applying constraints, generating the bitstream, and programming the Boolean Board.

The Boolean Board runs the design directly on FPGA fabric as soon as it's programmed — there's no embedded OS or Python host environment involved (unlike Zynq/PYNQ-style boards).

### 2. Simulate (optional, before hardware bring-up)
See [`sim/README.md`](sim/README.md) for running the included testbench with Icarus Verilog or your simulator of choice.

---

## 🧩 Module Summary

| Module | Purpose |
|---|---|
| `oled_traffic_light` | Top-level integration of all submodules |
| `traffic_light_fsm_dynamic` | Core adaptive RED/YELLOW/GREEN state machine |
| `keypad_scanner` | Scans 4×4 keypad, outputs key + valid strobe |
| `clk_divider` | Generates 1kHz clock from 100MHz system clock |
| `sevenseg_timer_mux` | Drives 4-digit multiplexed countdown display |
| `decoder` | Hex-to-7-segment decoder (shared by both displays) |
| `traffic_light_pixel_rom` | Combinational pixel generator for OLED traffic light graphic |
| `ssd1331_init` | SSD1331 OLED power-up/configuration sequence |
| `spi_master` | Generic SPI Mode 0 master used for all OLED communication |

Full per-module documentation, port descriptions, and design notes are in [`rtl/README.md`](rtl/README.md).

---

## 🚀 Future Improvements

- Use the Boolean Board's onboard 8-digit 7-segment display and pushbuttons/switches instead of (or alongside) external modules, to reduce wiring.
- Replace keypad-based vehicle count entry with a real IR/ultrasonic sensor or camera-based vehicle detection feeding the same `vehicle_count` input.
- Add pedestrian crossing signal logic.
- Multi-intersection coordination.

---

## 📄 License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

## 👤 Author

**Milan** — RSET
