// ============================================================
// clk_divider.v
// Chia xung 50 MHz xuong 1 Hz (dem den 25_000_000)
// ============================================================
module clk_divider (
    input  wire clk_50mhz,
    input  wire rst_n,
    output reg  clk_1hz
);
    parameter CLK_DIV = 25_000_000;   // 50MHz / 2 = 1Hz toggle

    reg [24:0] cnt;

    always @(posedge clk_50mhz or negedge rst_n) begin
        if (!rst_n) begin
            cnt     <= 0;
            clk_1hz <= 0;
        end else begin
            if (cnt == CLK_DIV - 1) begin
                cnt     <= 0;
                clk_1hz <= ~clk_1hz;
            end else begin
                cnt <= cnt + 1;
            end
        end
    end
endmodule
