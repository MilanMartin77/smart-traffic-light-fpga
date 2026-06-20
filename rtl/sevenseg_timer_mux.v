// =============================================================================
// Module  : sevenseg_timer_mux
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   4-digit multiplexed 7-segment display driver for the countdown timer.
//   Accepts up to 9999 (14-bit input). Scans digits at the 1kHz input clock.
//   Active-low anode (an_timer) and active-low cathode (seg_timer) outputs.
//
//   Digit assignment (left to right): thousands, hundreds, tens, ones
// =============================================================================
module sevenseg_timer_mux(
    input      clk,
    input      rst,
    input      [13:0] timer,
    output reg [3:0]  an_timer,
    output reg [6:0]  seg_timer
);
    reg [1:0] scan_cnt;

    wire [3:0] timer_thousands = (timer / 14'd1000) % 14'd10;
    wire [3:0] timer_hundreds  = (timer / 14'd100)  % 14'd10;
    wire [3:0] timer_tens      = (timer / 14'd10)   % 14'd10;
    wire [3:0] timer_ones      =  timer              % 14'd10;

    reg  [3:0] digit_timer;
    wire [6:0] seg_timer_out;
    decoder dec_timer(.hex(digit_timer), .seg(seg_timer_out));

    always @(posedge clk or posedge rst) begin
        if (rst) scan_cnt <= 2'd0;
        else     scan_cnt <= scan_cnt + 1;
    end

    always @(*) begin
        an_timer   = 4'b1111;
        digit_timer = timer_ones;
        case (scan_cnt)
            2'd0: begin an_timer = 4'b1110; digit_timer = timer_ones;      end
            2'd1: begin an_timer = 4'b1101; digit_timer = timer_tens;      end
            2'd2: begin an_timer = 4'b1011; digit_timer = timer_hundreds;  end
            2'd3: begin an_timer = 4'b0111; digit_timer = timer_thousands; end
        endcase
        seg_timer = seg_timer_out;
    end
endmodule
