// =============================================================================
// Module  : oled_traffic_light (Top-Level)
// Project : Smart Traffic Light System
// Board   : Real Digital Boolean Board (Spartan-7 XC7S50)
// Author  : Milan
// Description:
//   Top-level module integrating:
//     - 4x4 matrix keypad scanner (vehicle count input)
//     - Dynamic traffic light FSM (RED/YELLOW/GREEN with adaptive green time)
//     - Dual 7-segment display (countdown timer + vehicle count)
//     - SSD1331 96x64 OLED display via SPI (shows active traffic light state)
// =============================================================================
module oled_traffic_light(
    input  clk_100MHz,
    input  rst,
    input  [3:0] row,
    output [3:0] col,
    // OLED SSD1331 SPI interface
    output sclk,
    output mosi,
    output cs,
    output dc,
    output res_n,
    output vccen,
    output pmoden,
    // 7-segment: left display (countdown timer)
    output [3:0] an_timer,
    output [6:0] seg_timer,
    // 7-segment: right display (vehicle count)
    output [3:0] an_count,
    output [6:0] seg_count
);

    // -------------------------------------------------------------------------
    // Clock divider: 100MHz -> 1kHz for keypad scan & 7-seg multiplex
    // -------------------------------------------------------------------------
    wire clk_1kHz;
    clk_divider div (
        .clk_100MHz(clk_100MHz),
        .reset(rst),
        .clk_1kHz(clk_1kHz)
    );

    // -------------------------------------------------------------------------
    // Keypad scanner
    // -------------------------------------------------------------------------
    wire [3:0] key;
    wire key_valid;
    keypad_scanner scanner (
        .clk(clk_1kHz),
        .rst(rst),
        .row(row),
        .col(col),
        .key(key),
        .key_valid(key_valid)
    );

    // -------------------------------------------------------------------------
    // Vehicle count register
    // Updated on rising edge of key_valid; cleared on green phase reset
    // -------------------------------------------------------------------------
    reg [3:0] vehicle_count;
    reg prev_key_valid;
    wire green_phase_reset;

    always @(posedge clk_100MHz or posedge rst) begin
        if (rst) begin
            vehicle_count  <= 0;
            prev_key_valid <= 0;
        end else begin
            if (green_phase_reset)
                vehicle_count <= 0;
            else if (key_valid && !prev_key_valid)
                vehicle_count <= key;
            prev_key_valid <= key_valid;
        end
    end

    // -------------------------------------------------------------------------
    // Traffic Light FSM
    // -------------------------------------------------------------------------
    wire [1:0]  light_state;
    wire [13:0] timer_val;
    traffic_light_fsm_dynamic fsm(
        .clk(clk_100MHz),
        .rst(rst),
        .vehicle_count(vehicle_count),
        .light_state(light_state),
        .time_left(timer_val),
        .green_phase_reset(green_phase_reset)
    );

    // -------------------------------------------------------------------------
    // Timer 7-segment display (4-digit, multiplexed)
    // -------------------------------------------------------------------------
    sevenseg_timer_mux timer_mux(
        .clk(clk_1kHz),
        .rst(rst),
        .timer(timer_val),
        .an_timer(an_timer),
        .seg_timer(seg_timer)
    );

    // -------------------------------------------------------------------------
    // Vehicle count display (single digit, rightmost anode)
    // -------------------------------------------------------------------------
    assign an_count = 4'b1110;
    decoder dec_count(
        .hex(vehicle_count),
        .seg(seg_count)
    );

    // -------------------------------------------------------------------------
    // OLED SSD1331 pixel-drawing FSM
    // -------------------------------------------------------------------------
    wire spi_done, spi_start, init_done;
    wire [7:0]  spi_data;
    wire        sclk_int, mosi_int, cs_int, dc_init, res_n_init;
    wire [15:0] rgb_pixel;
    reg  [7:0]  draw_spi_data;
    reg         draw_spi_start = 0, draw_dc = 0, drawing = 0;
    reg  [6:0]  pixel_x = 0, pixel_y = 0;
    reg  [3:0]  draw_state = 0;
    reg  [1:0]  light_state_d;
    wire        state_change = (light_state != light_state_d);

    assign sclk   = sclk_int;
    assign mosi   = mosi_int;
    assign cs     = cs_int;
    assign dc     = drawing ? draw_dc : dc_init;
    assign res_n  = res_n_init;
    assign vccen  = 1'b1;
    assign pmoden = 1'b1;

    ssd1331_init oled_init (
        .clk(clk_100MHz), .rst(rst),
        .spi_data(spi_data), .spi_start(spi_start), .spi_done(spi_done),
        .dc(dc_init), .res_n(res_n_init), .init_done(init_done)
    );

    spi_master spi (
        .clk(clk_100MHz), .rst(rst),
        .data_in(drawing ? draw_spi_data : spi_data),
        .start(drawing ? draw_spi_start : spi_start),
        .sclk(sclk_int), .mosi(mosi_int), .cs(cs_int), .done(spi_done)
    );

    traffic_light_pixel_rom light_rom(
        .x(pixel_x), .y(pixel_y),
        .light_sel(light_state),
        .rgb(rgb_pixel)
    );

    always @(posedge clk_100MHz or posedge rst) begin
        if (rst) begin
            draw_state <= 0; drawing <= 0; draw_spi_start <= 0;
            pixel_x <= 0; pixel_y <= 0; light_state_d <= 0;
        end else if (init_done) begin
            light_state_d <= light_state;
            case (draw_state)
                // Set column address: 0..95
                0: begin draw_spi_data <= 8'h15; draw_spi_start <= 1; draw_dc <= 0; drawing <= 1; draw_state <= 1; end
                1: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= 8'd0;  draw_spi_start <= 1; draw_state <= 2; end end
                2: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= 8'd95; draw_spi_start <= 1; draw_state <= 3; end end
                // Set row address: 0..63
                3: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= 8'h75; draw_spi_start <= 1; draw_state <= 4; end end
                4: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= 8'd0;  draw_spi_start <= 1; draw_state <= 5; end end
                5: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= 8'd63; draw_spi_start <= 1; draw_state <= 6; end end
                // Switch to data mode, reset pixel coordinates
                6: begin draw_spi_start <= 0; if (spi_done) begin draw_dc <= 1; pixel_x <= 0; pixel_y <= 0; draw_state <= 7; end end
                // Send high byte of RGB565
                7: begin draw_spi_data <= rgb_pixel[15:8]; draw_spi_start <= 1; draw_state <= 8; end
                // Send low byte of RGB565
                8: begin draw_spi_start <= 0; if (spi_done) begin draw_spi_data <= rgb_pixel[7:0]; draw_spi_start <= 1; draw_state <= 9; end end
                // Advance pixel coordinates
                9: begin
                    draw_spi_start <= 0;
                    if (spi_done) begin
                        if (pixel_x < 95) pixel_x <= pixel_x + 1;
                        else begin
                            pixel_x <= 0;
                            if (pixel_y < 63) pixel_y <= pixel_y + 1;
                            else begin pixel_y <= 0; draw_state <= 10; end
                        end
                        if (draw_state != 10) draw_state <= 7;
                    end
                end
                // Wait for traffic light state change, then redraw
                10: begin if (state_change) draw_state <= 6; end
                default: draw_state <= 0;
            endcase
        end
    end

endmodule
