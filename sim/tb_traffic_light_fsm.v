// =============================================================================
// Testbench : tb_traffic_light_fsm.v
// Project   : Smart Traffic Light System
// Author    : Milan
// Description:
//   Basic simulation testbench for traffic_light_fsm_dynamic.
//   Uses a scaled-down CNT_1S parameter so a full RED/YELLOW/GREEN cycle
//   completes quickly in simulation (real hardware uses 100_000_000).
//
//   Run with any standard Verilog simulator, e.g.:
//     iverilog -o sim.out tb_traffic_light_fsm.v ../rtl/traffic_light_fsm_dynamic.v
//     vvp sim.out
// =============================================================================
`timescale 1ns/1ps

module tb_traffic_light_fsm;

    reg clk;
    reg rst;
    reg [3:0] vehicle_count;
    wire [1:0] light_state;
    wire [13:0] time_left;
    wire green_phase_reset;

    // Scaled down: 10 clock cycles = "1 second" for fast simulation
    traffic_light_fsm_dynamic #(.CNT_1S(10)) dut (
        .clk(clk),
        .rst(rst),
        .vehicle_count(vehicle_count),
        .light_state(light_state),
        .time_left(time_left),
        .green_phase_reset(green_phase_reset)
    );

    // 100MHz-equivalent clock (10ns period) — period itself doesn't matter
    // for functional sim, only relative timing via CNT_1S
    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_traffic_light_fsm.vcd");
        $dumpvars(0, tb_traffic_light_fsm);

        clk = 0;
        rst = 1;
        vehicle_count = 4'd2; // low count -> expect short green (24 "seconds")

        #20 rst = 0;

        // Let it run through RED -> YELLOW -> GREEN (short) -> RED
        #3000;

        // Change vehicle count for next cycle -> expect long green (31 "seconds")
        vehicle_count = 4'd9;

        #3000;

        $display("Simulation complete.");
        $finish;
    end

    // Monitor state transitions
    always @(light_state) begin
        case (light_state)
            2'd0: $display("[%0t] State: RED,    time_left=%0d, vehicle_count=%0d", $time, time_left, vehicle_count);
            2'd1: $display("[%0t] State: YELLOW, time_left=%0d, vehicle_count=%0d", $time, time_left, vehicle_count);
            2'd2: $display("[%0t] State: GREEN,  time_left=%0d, vehicle_count=%0d", $time, time_left, vehicle_count);
        endcase
    end

endmodule
