// =============================================================================
// Module  : clk_divider
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   Divides 100 MHz system clock to 1 kHz output clock.
//   Toggle at count 49,999 → half-period = 50,000 cycles → f = 1 kHz.
// =============================================================================
module clk_divider(
    input  wire clk_100MHz,
    input  wire reset,
    output reg  clk_1kHz
);
    reg [16:0] count;
    always @(posedge clk_100MHz or posedge reset) begin
        if (reset) begin
            count    <= 17'd0;
            clk_1kHz <= 1'b0;
        end else if (count == 17'd49_999) begin
            clk_1kHz <= ~clk_1kHz;
            count    <= 17'd0;
        end else begin
            count <= count + 1;
        end
    end
endmodule
