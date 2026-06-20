# Simulation

This folder contains a basic testbench to verify the core FSM logic before deploying to hardware.

## Files

| File | Description |
|---|---|
| `tb_traffic_light_fsm.v` | Testbench for `traffic_light_fsm_dynamic`. Uses a scaled-down `CNT_1S` parameter (10 cycles = "1 second") so a full RED→YELLOW→GREEN→RED cycle completes in microseconds of simulation time instead of real seconds. |

## Running with Icarus Verilog

```bash
cd sim
iverilog -o sim_fsm.out tb_traffic_light_fsm.v ../rtl/traffic_light_fsm_dynamic.v
vvp sim_fsm.out
```

This prints each state transition along with `time_left` and the sampled `vehicle_count`, e.g.:

```
State: RED,    time_left=15, vehicle_count=2
State: YELLOW, time_left=10, vehicle_count=2
State: GREEN,  time_left=23, vehicle_count=2     <- short green (count <= 5)
State: RED,    time_left=15, vehicle_count=9
...
State: GREEN,  time_left=30, vehicle_count=9     <- long green (count > 5)
```

A `tb_traffic_light_fsm.vcd` waveform file is also generated, viewable in GTKWave:

```bash
gtkwave tb_traffic_light_fsm.vcd
```

## Verifying the full design elaborates

To confirm all RTL modules connect together without syntax/port errors (without running a full testbench against the top level, which would require a SPI/OLED behavioral model):

```bash
cd rtl
iverilog -o /tmp/full_elab.out oled_traffic_light.v traffic_light_fsm_dynamic.v \
    keypad_scanner.v clk_divider.v sevenseg_timer_mux.v decoder.v \
    traffic_light_pixel_rom.v ssd1331_init.v spi_master.v
```

No errors indicates all port connections and module instantiations are consistent.

## Extending simulation coverage

Possible additions if you want deeper verification:
- A behavioral SPI slave model mimicking SSD1331 ACK/timing to test `spi_master` and `ssd1331_init` end-to-end.
- A keypad stimulus generator to test `keypad_scanner` debounce behavior under bouncy input.
- Assertions checking `time_left` never underflows and `light_state` only takes valid values (0,1,2).
