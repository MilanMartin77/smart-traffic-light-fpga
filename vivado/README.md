# Vivado Project Setup — Real Digital Boolean Board

Instructions to build and program the bitstream for this design on the Boolean Board.

## Requirements

- **AMD Vivado Design Suite** (WebPACK edition is sufficient) — supports the Spartan-7 family used on the Boolean Board.
- Boolean Board (XC7S50 Spartan-7) with USB cable for power, programming, and UART.
- The Boolean Board is programmed and run as a **standalone FPGA** — there is no embedded processor, Linux, or Python runtime on this board (unlike Zynq-based boards). The bitstream runs directly on FPGA fabric the moment it's loaded.

## Steps

### 1. Create a new RTL project

1. Open Vivado → **File → New Project**.
2. Project type: **RTL Project** (sources can be added now or in the next step).
3. Add design sources: select all files in `rtl/`.
4. Add constraints: select `constraints/boolean_board_constraints.xdc`.
5. Default part: select **xc7s50csga324-1** (Boolean Board's Spartan-7 part). If a Boolean Board preset appears in the board selection tab (after installing Real Digital's board files), you can select that instead.
6. Finish the wizard.

### 2. Set the top module

In the **Sources** pane, right-click `oled_traffic_light` → **Set as Top**.

### 3. Verify / update constraints

Open `constraints/boolean_board_constraints.xdc` **before** running synthesis. The pin assignments included are a starting template — confirm they match:
- The Boolean Board's actual GPIO / 30-pin expansion connector (Pmod-style header) pin-out for whichever connector(s) you've wired the keypad, OLED, and 7-segment displays to.
- How you've physically wired each peripheral.

Refer to the official **Boolean Board Reference Manual** (available from Real Digital / AMD University Program) for the authoritative pin mapping of the expansion headers.

> Note: the Boolean Board also has its own onboard 8-digit 7-segment display, pushbuttons, and switches built in. This design currently routes its own external keypad and 7-segment digits through the expansion headers rather than using the onboard peripherals — if you'd prefer to use the Boolean Board's built-in 7-segment display and buttons instead of external modules, the constraints file and possibly the `sevenseg_timer_mux` digit-count logic would need to be adapted to match the onboard display's anode/cathode wiring.

### 4. Run Synthesis → Implementation → Generate Bitstream

In the Flow Navigator:
1. **Run Synthesis**
2. **Run Implementation**
3. **Generate Bitstream**

Review the timing summary after implementation — this design uses a fabric-generated clock (`clk_divider`) which Vivado will flag with constraint warnings; for this project's modest timing requirements this is generally acceptable, but check the report before deploying.

### 5. Program the board

1. Connect the Boolean Board's USB programming port to your computer.
2. In Vivado: **Open Hardware Manager → Open Target → Auto Connect**.
3. Select the generated `.bit` file and click **Program Device**.
4. The design begins running immediately on the FPGA fabric — there's no separate "boot" step.

To make the configuration persist across power cycles, generate a `.bin`/MCS file and program it into the board's onboard configuration flash (see your Boolean Board Reference Manual for the exact flash programming flow), rather than just loading the `.bit` file directly to volatile FPGA configuration memory.



