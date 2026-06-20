## =============================================================================
## File    : boolean_board_constraints.xdc
## Project : Smart Traffic Light System
## Board   : Real Digital Boolean Board (AMD/Xilinx Spartan-7 XC7S50)
## Author  : Milan
##
## NOTE: Pin assignments below are a starting template based on common Boolean
## Board GPIO/Pmod conventions. The Boolean board's onboard 8-digit 7-segment
## display, switches, and LEDs are NOT used directly here since this design
## drives its own external 7-segment digits, keypad, and OLED via the two
## 30-pin Pmod-capable expansion headers. Verify every pin below against your
## own Boolean Board Reference Manual / master XDC and your physical wiring
## before running synthesis.
## =============================================================================

## ---------------------------------------------------------------------------
## Clock (100 MHz system clock oscillator)
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN F22 IOSTANDARD LVCMOS33} [get_ports clk_100MHz]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} -add [get_ports clk_100MHz]

## ---------------------------------------------------------------------------
## Reset (onboard pushbutton)
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN G4 IOSTANDARD LVCMOS33} [get_ports rst]

## ---------------------------------------------------------------------------
## Keypad rows/cols — Pmod expansion connector JA (update to match wiring)
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN AB22 IOSTANDARD LVCMOS33} [get_ports {row[0]}]
set_property -dict {PACKAGE_PIN AB21 IOSTANDARD LVCMOS33} [get_ports {row[1]}]
set_property -dict {PACKAGE_PIN Y22  IOSTANDARD LVCMOS33} [get_ports {row[2]}]
set_property -dict {PACKAGE_PIN Y21  IOSTANDARD LVCMOS33} [get_ports {row[3]}]

set_property -dict {PACKAGE_PIN AA20 IOSTANDARD LVCMOS33} [get_ports {col[0]}]
set_property -dict {PACKAGE_PIN AB20 IOSTANDARD LVCMOS33} [get_ports {col[1]}]
set_property -dict {PACKAGE_PIN AA19 IOSTANDARD LVCMOS33} [get_ports {col[2]}]
set_property -dict {PACKAGE_PIN AB19 IOSTANDARD LVCMOS33} [get_ports {col[3]}]

## ---------------------------------------------------------------------------
## OLED SSD1331 — Pmod expansion connector JB (update to match wiring)
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN W19 IOSTANDARD LVCMOS33} [get_ports sclk]
set_property -dict {PACKAGE_PIN W18 IOSTANDARD LVCMOS33} [get_ports mosi]
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports cs]
set_property -dict {PACKAGE_PIN V18 IOSTANDARD LVCMOS33} [get_ports dc]
set_property -dict {PACKAGE_PIN U17 IOSTANDARD LVCMOS33} [get_ports res_n]
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports vccen]
set_property -dict {PACKAGE_PIN T17 IOSTANDARD LVCMOS33} [get_ports pmoden]

## ---------------------------------------------------------------------------
## 7-segment Timer Display (left, 4-digit multiplexed) — Pmod JC
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN N17 IOSTANDARD LVCMOS33} [get_ports {an_timer[0]}]
set_property -dict {PACKAGE_PIN P18 IOSTANDARD LVCMOS33} [get_ports {an_timer[1]}]
set_property -dict {PACKAGE_PIN N18 IOSTANDARD LVCMOS33} [get_ports {an_timer[2]}]
set_property -dict {PACKAGE_PIN P19 IOSTANDARD LVCMOS33} [get_ports {an_timer[3]}]

set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports {seg_timer[0]}]
set_property -dict {PACKAGE_PIN N19 IOSTANDARD LVCMOS33} [get_ports {seg_timer[1]}]
set_property -dict {PACKAGE_PIN M20 IOSTANDARD LVCMOS33} [get_ports {seg_timer[2]}]
set_property -dict {PACKAGE_PIN N20 IOSTANDARD LVCMOS33} [get_ports {seg_timer[3]}]
set_property -dict {PACKAGE_PIN L20 IOSTANDARD LVCMOS33} [get_ports {seg_timer[4]}]
set_property -dict {PACKAGE_PIN M21 IOSTANDARD LVCMOS33} [get_ports {seg_timer[5]}]
set_property -dict {PACKAGE_PIN L21 IOSTANDARD LVCMOS33} [get_ports {seg_timer[6]}]

## ---------------------------------------------------------------------------
## 7-segment Vehicle Count Display (right, single digit) — Pmod JD
## ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN K17 IOSTANDARD LVCMOS33} [get_ports {an_count[0]}]
set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports {an_count[1]}]
set_property -dict {PACKAGE_PIN J18 IOSTANDARD LVCMOS33} [get_ports {an_count[2]}]
set_property -dict {PACKAGE_PIN J19 IOSTANDARD LVCMOS33} [get_ports {an_count[3]}]

set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS33} [get_ports {seg_count[0]}]
set_property -dict {PACKAGE_PIN H18 IOSTANDARD LVCMOS33} [get_ports {seg_count[1]}]
set_property -dict {PACKAGE_PIN G17 IOSTANDARD LVCMOS33} [get_ports {seg_count[2]}]
set_property -dict {PACKAGE_PIN G18 IOSTANDARD LVCMOS33} [get_ports {seg_count[3]}]
set_property -dict {PACKAGE_PIN F18 IOSTANDARD LVCMOS33} [get_ports {seg_count[4]}]
set_property -dict {PACKAGE_PIN F19 IOSTANDARD LVCMOS33} [get_ports {seg_count[5]}]
set_property -dict {PACKAGE_PIN E18 IOSTANDARD LVCMOS33} [get_ports {seg_count[6]}]

## ---------------------------------------------------------------------------
## Bitstream config options
## ---------------------------------------------------------------------------
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
