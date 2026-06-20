// =============================================================================
// Module  : traffic_light_fsm_dynamic
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   Adaptive traffic light FSM with three states:
//     0 = RED    (fixed 16 seconds)
//     1 = YELLOW (fixed 11 seconds)
//     2 = GREEN  (24s if vehicle_count <= 5, else 31s)
//
//   vehicle_count is sampled at the YELLOW->GREEN transition.
//   green_phase_reset pulses HIGH for one clock cycle at GREEN->RED transition
//   to clear the vehicle count register in the top-level.
//
// Parameters:
//   CNT_1S : clock cycles per second (default 100_000_000 for 100 MHz)
// =============================================================================
module traffic_light_fsm_dynamic #(
    parameter CNT_1S = 100_000_000
)(
    input  clk,
    input  rst,
    input  [3:0] vehicle_count,
    output reg [1:0]  light_state,
    output reg [13:0] time_left,
    output reg        green_phase_reset
);
    reg [31:0] cnt;
    reg [1:0]  state, next_state;
    reg [13:0] green_duration, next_green_duration;
    reg [13:0] phase_duration;

    localparam RED_DURATION    = 14'd16;
    localparam YELLOW_DURATION = 14'd11;
    localparam GREEN_SHORT     = 14'd24;  // vehicle_count <= 5
    localparam GREEN_LONG      = 14'd31;  // vehicle_count  > 5

    // -------------------------------------------------------------------------
    // Combinational: next state & green duration decision
    // -------------------------------------------------------------------------
    always @(*) begin
        next_state          = state;
        next_green_duration = green_duration;
        phase_duration      = RED_DURATION;
        case (state)
            2'd0: begin // RED
                phase_duration = RED_DURATION;
                if (cnt >= (RED_DURATION * CNT_1S) - 1)
                    next_state = 2'd1;
            end
            2'd1: begin // YELLOW
                phase_duration = YELLOW_DURATION;
                if (cnt >= (YELLOW_DURATION * CNT_1S) - 1) begin
                    next_state = 2'd2;
                    next_green_duration = (vehicle_count > 4'd5) ? GREEN_LONG : GREEN_SHORT;
                end
            end
            2'd2: begin // GREEN
                phase_duration = green_duration;
                if (cnt >= (green_duration * CNT_1S) - 1)
                    next_state = 2'd0;
            end
            default: phase_duration = RED_DURATION;
        endcase
    end

    // -------------------------------------------------------------------------
    // Sequential: state register, counter, outputs
    // -------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state             <= 2'd0;
            cnt               <= 32'd0;
            green_duration    <= GREEN_SHORT;
            time_left         <= RED_DURATION - 14'd1;
            green_phase_reset <= 1'b0;
        end else begin
            green_phase_reset <= 1'b0;
            if (state != next_state) begin
                cnt <= 32'd0;
                if (next_state == 2'd2)
                    green_duration <= next_green_duration;
                if (state == 2'd2 && next_state == 2'd0)
                    green_phase_reset <= 1'b1;
                state <= next_state;
            end else begin
                cnt <= cnt + 1;
            end
            light_state <= state;
            if (cnt < (phase_duration * CNT_1S))
                time_left <= (phase_duration - 14'd1) - (cnt / CNT_1S);
            else
                time_left <= 14'd0;
        end
    end
endmodule
