// =============================================================================
// Module  : ssd1331_init
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   Initialization controller for SSD1331 96x64 RGB OLED.
//   Issues a hardware reset (res_n low for 2ms), waits 2ms, then sends
//   37 configuration commands over SPI. Asserts init_done when complete.
//
//   Command sequence configures: display off, remap, color depth, start line,
//   offset, multiplex, master, power, phase, clock, precharge, contrast,
//   VCOMH, and turns display on.
// =============================================================================
module ssd1331_init (
    input  wire clk,
    input  wire rst,
    output reg  [7:0] spi_data,
    output reg        spi_start,
    input  wire       spi_done,
    output reg        dc,
    output reg        res_n,
    output reg        init_done
);
    localparam S_IDLE     = 3'd0;
    localparam S_RESET    = 3'd1;
    localparam S_WAIT     = 3'd2;
    localparam S_SEND_CMD = 3'd3;
    localparam S_WAIT_SPI = 3'd4;
    localparam S_DONE     = 3'd5;

    localparam NUM_CMDS = 6'd37;
    localparam RST_HOLD = 20'd200_000;  // 2ms @ 100MHz

    reg [2:0]  state;
    reg [5:0]  cmd_idx;
    reg [19:0] rst_cnt;
    reg [7:0]  init_cmds [0:36];

    initial begin
        init_cmds[ 0] = 8'hAE; // Display off
        init_cmds[ 1] = 8'hA0; // Set re-map & color depth
        init_cmds[ 2] = 8'h72; // RGB color, 65K
        init_cmds[ 3] = 8'hA1; // Set display start line
        init_cmds[ 4] = 8'h00;
        init_cmds[ 5] = 8'hA2; // Set display offset
        init_cmds[ 6] = 8'h00;
        init_cmds[ 7] = 8'hA4; // Normal display (not all-on)
        init_cmds[ 8] = 8'hA8; // Set multiplex ratio
        init_cmds[ 9] = 8'h3F; // 64MUX
        init_cmds[10] = 8'hAD; // Set master configuration
        init_cmds[11] = 8'h8E;
        init_cmds[12] = 8'hB0; // Power save mode
        init_cmds[13] = 8'h0B;
        init_cmds[14] = 8'hB1; // Phase 1 & 2 period
        init_cmds[15] = 8'h31;
        init_cmds[16] = 8'hB3; // Display clock divider/oscillator frequency
        init_cmds[17] = 8'hF0;
        init_cmds[18] = 8'h8A; // Set second precharge speed channel A
        init_cmds[19] = 8'h64;
        init_cmds[20] = 8'h8B; // Set second precharge speed channel B
        init_cmds[21] = 8'h78;
        init_cmds[22] = 8'h8C; // Set second precharge speed channel C
        init_cmds[23] = 8'h64;
        init_cmds[24] = 8'hBB; // Set precharge level
        init_cmds[25] = 8'h3A;
        init_cmds[26] = 8'hBE; // Set VCOMH voltage
        init_cmds[27] = 8'h3E;
        init_cmds[28] = 8'h87; // Master current attenuation
        init_cmds[29] = 8'h06;
        init_cmds[30] = 8'h81; // Contrast for channel A (Red)
        init_cmds[31] = 8'h91;
        init_cmds[32] = 8'h82; // Contrast for channel B (Green)
        init_cmds[33] = 8'h50;
        init_cmds[34] = 8'h83; // Contrast for channel C (Blue)
        init_cmds[35] = 8'h7D;
        init_cmds[36] = 8'hAF; // Display ON
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= S_RESET;
            cmd_idx   <= 6'd0;
            spi_start <= 1'b0;
            spi_data  <= 8'd0;
            dc        <= 1'b0;
            res_n     <= 1'b0;
            init_done <= 1'b0;
            rst_cnt   <= 20'd0;
        end else begin
            case (state)
                S_RESET: begin
                    res_n   <= 1'b0;
                    rst_cnt <= rst_cnt + 1;
                    if (rst_cnt > RST_HOLD) begin
                        res_n   <= 1'b1;
                        rst_cnt <= 20'd0;
                        state   <= S_WAIT;
                    end
                end
                S_WAIT: begin
                    rst_cnt <= rst_cnt + 1;
                    if (rst_cnt > RST_HOLD) begin
                        rst_cnt <= 20'd0;
                        state   <= S_SEND_CMD;
                    end
                end
                S_SEND_CMD: begin
                    if (cmd_idx < NUM_CMDS) begin
                        spi_data  <= init_cmds[cmd_idx];
                        spi_start <= 1'b1;
                        dc        <= 1'b0;
                        state     <= S_WAIT_SPI;
                    end else begin
                        state     <= S_DONE;
                        init_done <= 1'b1;
                    end
                end
                S_WAIT_SPI: begin
                    spi_start <= 1'b0;
                    if (spi_done) begin
                        cmd_idx <= cmd_idx + 1;
                        state   <= S_SEND_CMD;
                    end
                end
                S_DONE: begin
                    // Idle — init complete
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
