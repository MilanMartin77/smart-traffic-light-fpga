// =============================================================================
// Module  : spi_master
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   Simple SPI Mode 0 master (CPOL=0, CPHA=0). Transmits 8-bit data MSB-first.
//   CS asserted low for the duration of the transfer. 'done' pulses high for
//   one clock cycle after the last bit has been clocked out.
// =============================================================================
module spi_master(
    input  clk,
    input  rst,
    input  [7:0] data_in,
    input  start,
    output reg sclk,
    output reg mosi,
    output reg cs,
    output reg done
);
    localparam IDLE     = 2'd0;
    localparam LOAD     = 2'd1;
    localparam TRANSFER = 2'd2;
    localparam FINISH   = 2'd3;

    reg [3:0] bit_cnt;
    reg [7:0] shift_reg;
    reg [1:0] state;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            sclk      <= 1'b0;  // Mode 0: idle low
            mosi      <= 1'b0;
            cs        <= 1'b1;
            done      <= 1'b0;
            bit_cnt   <= 4'd0;
            shift_reg <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    sclk <= 1'b0;
                    cs   <= 1'b1;
                    done <= 1'b0;
                    if (start) begin
                        cs        <= 1'b0;
                        shift_reg <= data_in;
                        bit_cnt   <= 4'd7;
                        state     <= LOAD;
                    end
                end
                LOAD: begin
                    mosi  <= shift_reg[7];
                    state <= TRANSFER;
                end
                TRANSFER: begin
                    sclk  <= 1'b1;
                    state <= FINISH;
                end
                FINISH: begin
                    sclk      <= 1'b0;
                    shift_reg <= {shift_reg[6:0], 1'b0};
                    if (bit_cnt == 4'd0) begin
                        cs    <= 1'b1;
                        done  <= 1'b1;
                        state <= IDLE;
                    end else begin
                        bit_cnt <= bit_cnt - 1;
                        state   <= LOAD;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
