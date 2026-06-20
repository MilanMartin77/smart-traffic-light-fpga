# RTL Module Documentation

This document describes every Verilog module in `rtl/`, including ports, internal behavior, and design notes. Modules are listed in roughly hierarchical order (top-level first, then leaf modules).

---

## `oled_traffic_light.v` — Top-Level Module

Integrates all subsystems: keypad input, the traffic light FSM, both 7-segment displays, and the OLED draw pipeline.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk_100MHz` | in | 1 | System clock |
| `rst` | in | 1 | Active-high synchronous-to-async reset |
| `row` | in | 4 | Keypad row inputs |
| `col` | out | 4 | Keypad column drive (active low) |
| `sclk` | out | 1 | OLED SPI clock |
| `mosi` | out | 1 | OLED SPI data |
| `cs` | out | 1 | OLED SPI chip select (active low) |
| `dc` | out | 1 | OLED data/command select |
| `res_n` | out | 1 | OLED reset (active low) |
| `vccen` | out | 1 | OLED VCC enable |
| `pmoden` | out | 1 | OLED panel power enable |
| `an_timer` | out | 4 | Countdown display anodes (active low) |
| `seg_timer` | out | 7 | Countdown display segments (active low) |
| `an_count` | out | 4 | Vehicle count display anodes (active low) |
| `seg_count` | out | 7 | Vehicle count display segments (active low) |

**Internal behavior**

- Instantiates `clk_divider` to produce a 1kHz clock for keypad scanning and 7-segment multiplexing.
- Latches a new `vehicle_count` whenever a key press is detected (rising edge of `key_valid`), and clears it when `green_phase_reset` pulses (i.e. right after a GREEN phase ends).
- Drives a dedicated pixel-streaming FSM (`draw_state`) that, once OLED initialization (`init_done`) completes, sets the OLED's column/row address window and streams 96×64 RGB565 pixels read from `traffic_light_pixel_rom`. Redraw is triggered only when `light_state` changes, avoiding constant SPI traffic.

---

## `traffic_light_fsm_dynamic.v` — Adaptive Traffic Light FSM

The core control logic. Three-state FSM (RED → YELLOW → GREEN → RED …) with a vehicle-count-dependent GREEN duration.

**Parameters**

| Parameter | Default | Description |
|---|---|---|
| `CNT_1S` | `100_000_000` | Clock cycles per simulated second. Set to your actual clock frequency. |

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock |
| `rst` | in | 1 | Reset |
| `vehicle_count` | in | 4 | Vehicle count, sampled at YELLOW→GREEN transition |
| `light_state` | out | 2 | `0`=RED, `1`=YELLOW, `2`=GREEN |
| `time_left` | out | 14 | Seconds remaining in current phase |
| `green_phase_reset` | out | 1 | One-cycle pulse at GREEN→RED transition |

**Timing**

| State | Duration |
|---|---|
| RED | 16 s |
| YELLOW | 11 s |
| GREEN | 24 s if `vehicle_count <= 5`, else 31 s |

**Design notes**

- `vehicle_count` is sampled combinationally only at the instant the YELLOW phase's counter expires, so changing the keypad input mid-RED or mid-GREEN has no effect on the current cycle — only the *next* GREEN phase.
- `green_phase_reset` is used by the top-level to clear the vehicle count register so a new value must be entered each cycle.
- `time_left` is computed as `phase_duration - 1 - elapsed_seconds`, giving a clean countdown to 0.

---

## `keypad_scanner.v` — 4×4 Matrix Keypad Scanner

Scans a standard 4×4 matrix keypad by driving one column low at a time (rotating every clock of the 1kHz scan clock) and sampling the four row inputs.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Scan clock (1kHz recommended) |
| `rst` | in | 1 | Reset |
| `row` | in | 4 | Row inputs (active low when pressed) |
| `col` | out | 4 | Column drive (active low, one-hot rotating) |
| `key` | out | 4 | Decoded key value (0-F) |
| `key_valid` | out | 1 | One-cycle strobe when a key is detected |

**Key map**

```
col0: 1 4 7 0
col1: 2 5 8 F
col2: 3 6 9 E
col3: A B C D
```

**Design notes**

- No software debounce is implemented; the 1kHz scan rate combined with mechanical keypads typically gives acceptable results, but you may want to add a debounce filter for production use.
- `key_valid` is asserted for exactly one `clk` cycle when a press is detected on the currently active column.

---

## `clk_divider.v` — Clock Divider

Divides the 100MHz system clock down to 1kHz.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk_100MHz` | in | 1 | Input clock |
| `reset` | in | 1 | Reset |
| `clk_1kHz` | out | 1 | Output clock (1kHz, ~50% duty cycle) |

Toggles output every 50,000 input clock cycles (count reaches 49,999), giving a 100,000-cycle period at 100MHz = 1ms = 1kHz.

> **Note:** This is a clock generated in fabric logic (not a BUFG/MMCM). For most use cases in this project (keypad scan, 7-seg multiplex) this is acceptable, but be aware of potential timing closure / clock-domain-crossing considerations if extending the design.

---

## `sevenseg_timer_mux.v` — Countdown Timer Display Driver

Drives a 4-digit common-anode 7-segment display in multiplexed (time-division) fashion to show the `timer` countdown value (0–9999).

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Scan/mux clock |
| `rst` | in | 1 | Reset |
| `timer` | in | 14 | Value to display (BCD-decomposed internally) |
| `an_timer` | out | 4 | Anode select, active low, one-hot |
| `seg_timer` | out | 7 | Segment pattern, active low |

Cycles through ones → tens → hundreds → thousands digit on each rising edge of `clk`, using a shared `decoder` instance to convert each BCD digit to a 7-segment pattern.

---

## `decoder.v` — Hex-to-7-Segment Decoder

Combinational lookup table converting a 4-bit hex value (0–F) to an active-low 7-segment pattern. Shared by both `sevenseg_timer_mux` and the vehicle count display in the top-level module.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `hex` | in | 4 | Value to decode (0-F) |
| `seg` | out | 7 | Segment pattern `{g,f,e,d,c,b,a}`, active low |

---

## `traffic_light_pixel_rom.v` — OLED Pixel Generator

Purely combinational module that, given a pixel coordinate `(x, y)` and the current `light_sel` state, returns the RGB565 color that pixel should be. Used by the top-level draw FSM to stream a full 96×64 frame to the OLED.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `x` | in | 7 | Pixel column (0-95) |
| `y` | in | 7 | Pixel row (0-63) |
| `light_sel` | in | 2 | Currently active light: 0=RED, 1=YELLOW, 2=GREEN |
| `rgb` | out | 16 | RGB565 color for this pixel |

**Layout**

- Background fill color outside the housing box.
- A black-bordered rectangular housing from `(24,22)` to `(72,43)`.
- Three circular indicator lights (radius 6px) inside the housing at x-centers 34, 48, 62 (all at y-center 32), representing RED, YELLOW, GREEN respectively.
- Only the circle matching `light_sel` is drawn in its true color; the other two are drawn gray to indicate "off."

---

## `ssd1331_init.v` — OLED Initialization Sequence

Performs the SSD1331 power-up sequence: asserts hardware reset for 2ms, waits 2ms, then transmits 37 configuration command bytes over SPI (via the shared `spi_master`), and asserts `init_done` once complete.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock |
| `rst` | in | 1 | Reset |
| `spi_data` | out | 8 | Byte to send via SPI |
| `spi_start` | out | 1 | Pulse to start an SPI transfer |
| `spi_done` | in | 1 | SPI transfer complete |
| `dc` | out | 1 | Data/command select (0 during init = command mode) |
| `res_n` | out | 1 | OLED hardware reset, active low |
| `init_done` | out | 1 | Asserted once all 37 commands have been sent |

See inline comments in the source for what each of the 37 commands configures (remap, multiplex ratio, clock divider, precharge timing, contrast, VCOMH, display on, etc.).

---

## `spi_master.v` — SPI Mode 0 Master

Generic, reusable SPI master used both during OLED initialization and pixel streaming. Mode 0 (CPOL=0, CPHA=0), MSB-first, 8 bits per transfer.

**Ports**

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock (SPI clock is derived directly from this; no separate divider) |
| `rst` | in | 1 | Reset |
| `data_in` | in | 8 | Byte to transmit |
| `start` | in | 1 | Pulse to begin transfer |
| `sclk` | out | 1 | SPI clock |
| `mosi` | out | 1 | SPI data out |
| `cs` | out | 1 | Chip select, active low, held low for full transfer |
| `done` | out | 1 | One-cycle pulse when transfer completes |

> **Note:** `sclk` toggles on every clock cycle of `clk`, meaning the SPI clock frequency equals `clk_100MHz`. Verify this against the SSD1331's maximum SPI clock rating for your specific part/wiring; if needed, add a clock divider ahead of this module to slow down `sclk`.
