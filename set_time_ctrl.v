module set_time_ctrl (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        key0_n,
    input  wire        key1_n,
    input  wire [9:0]  sw,
    output wire        set_mode,
    output wire [2:0]  set_field,
    output reg         inc_pulse,
    output reg         dec_pulse
);
    assign set_mode  = sw[9];
    assign set_field = sw[2:0];

    // Chống rung (Debounce)
    reg [19:0] count0, count1;
    reg k0_stable, k1_stable;
    
    always @(posedge clk) begin
        // Debounce KEY0
        if (key0_n == k0_stable) count0 <= 0;
        else begin
            count0 <= count0 + 1;
            if (count0 == 1_000_000) k0_stable <= key0_n;
        end
        
        // Debounce KEY1
        if (key1_n == k1_stable) count1 <= 0;
        else begin
            count1 <= count1 + 1;
            if (count1 == 1_000_000) k1_stable <= key1_n;
        end
    end

    // Phát hiện cạnh xuống (Edge Detection)
    reg k0_prev, k1_prev;
    always @(posedge clk) begin
        k0_prev <= k0_stable;
        inc_pulse <= (k0_prev == 1'b1 && k0_stable == 1'b0);
        
        k1_prev <= k1_stable;
        dec_pulse <= (k1_prev == 1'b1 && k1_stable == 1'b0);
    end
endmodule