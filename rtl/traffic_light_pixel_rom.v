// =============================================================================
// Module  : traffic_light_pixel_rom
// Project : Smart Traffic Light System
// Author  : Milan
// Description:
//   Combinational pixel generator for SSD1331 96x64 OLED display.
//   Renders a traffic light housing with three circular indicators.
//   Only the active light (light_sel) is shown in color; others are gray.
//
//   Display layout (96x64 pixels):
//     Background fill : BKG (dark blue-gray, RGB565 = 0x3186)
//     Housing box     : x=24..72, y=22..43, black fill, black border
//     Circle 0 (RED)  : center (34, 32), radius 6
//     Circle 1 (YEL)  : center (48, 32), radius 6
//     Circle 2 (GRN)  : center (62, 32), radius 6
//
//   RGB565 color encoding (16-bit): {R[4:0], G[5:0], B[4:0]}
// =============================================================================
module traffic_light_pixel_rom(
    input      [6:0] x,
    input      [6:0] y,
    input      [1:0] light_sel,   // 0=RED active, 1=YELLOW active, 2=GREEN active
    output reg [15:0] rgb
);
    localparam BLACK  = 16'h0000;
    localparam GRAY   = 16'h8410;
    localparam RED    = 16'hF800;
    localparam YELLOW = 16'hFFE0;
    localparam GREEN  = 16'h07E0;
    localparam BKG    = 16'h3186;

    localparam integer RADIUS = 6;
    localparam integer CY     = 32;

    integer dx, dy, dist2;

    always @(*) begin
        rgb = BKG;  // default background
        if (x >= 7'd24 && x <= 7'd72 && y >= 7'd22 && y <= 7'd43) begin
            if (x == 7'd24 || x == 7'd72 || y == 7'd22 || y == 7'd43) begin
                rgb = BLACK;  // housing border
            end else begin
                // Default interior to black
                rgb = BLACK;

                // Circle 0 - RED light (center x=34)
                dx = x - 34; dy = y - CY; dist2 = dx*dx + dy*dy;
                if (dist2 < RADIUS*RADIUS)
                    rgb = (light_sel == 2'd0) ? RED : GRAY;

                // Circle 1 - YELLOW light (center x=48)
                dx = x - 48; dy = y - CY; dist2 = dx*dx + dy*dy;
                if (dist2 < RADIUS*RADIUS)
                    rgb = (light_sel == 2'd1) ? YELLOW : GRAY;

                // Circle 2 - GREEN light (center x=62)
                dx = x - 62; dy = y - CY; dist2 = dx*dx + dy*dy;
                if (dist2 < RADIUS*RADIUS)
                    rgb = (light_sel == 2'd2) ? GREEN : GRAY;
            end
        end
    end
endmodule
