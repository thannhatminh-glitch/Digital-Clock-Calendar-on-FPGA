module top_module (
    input  wire        MAX10_CLK1_50,   // 50 MHz
    input  wire [1:0]  KEY,             // KEY0=Tang, KEY1=Giam
    input  wire [9:0]  SW,              // SW[9]=SetMode, SW[8]=ViewMode, SW[2:0]=Field
    output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output wire [9:0]  LEDR,
    
    output wire        rs,   
    output wire        rw,    
    output wire        e,     
    output wire [7:0]  d      
);

    wire [5:0]  sec, min;
    wire [4:0]  hour, day;
    wire [3:0]  month;
    wire [11:0] year;
    wire        set_mode, inc_pulse, dec_pulse;
    wire [2:0]  set_field;
    
    wire view_date_mode = SW[8]; 

    // Tạo xung 1Hz Pulse
    reg [25:0] clk_cnt;
    reg clk_1hz_p;
    always @(posedge MAX10_CLK1_50) begin
        if (clk_cnt == 49_999_999) begin
            clk_cnt <= 0;
            clk_1hz_p <= 1'b1;
        end else begin
            clk_cnt <= clk_cnt + 1;
            clk_1hz_p <= 1'b0;
        end
    end
     
    // Hiển thị LCD
	 lcd_16x2_ctrl u_lcd (
        .clk      (MAX10_CLK1_50),
        .rst_n    (1'b1),
        .hour     (hour), .min(min), .sec(sec),
        .day      (day), .month(month), .year(year),
        .lcd_rs   (rs),    // Nối vào cổng rs mới
        .lcd_rw   (rw),    
        .lcd_en   (e),     // Nối vào cổng e mới
        .lcd_data (d)      // Nối vào cổng d mới
    );
     
    // Xử lý nút nhấn
    set_time_ctrl u_set (
        .clk       (MAX10_CLK1_50),
        .rst_n     (1'b1),
        .key0_n    (KEY[0]),
        .key1_n    (KEY[1]),
        .sw        (SW),
        .set_mode  (set_mode),
        .set_field (set_field),
        .inc_pulse (inc_pulse),
        .dec_pulse (dec_pulse)
    );

    // Quản lý thời gian
    timekeeping u_time (
        .clk       (MAX10_CLK1_50),
        .clk_1hz_p (clk_1hz_p),
        .rst_n     (1'b1), 
        .set_mode  (set_mode),
        .set_field (set_field),
        .inc_pulse (inc_pulse),
        .dec_pulse (dec_pulse),
        .sec(sec), .min(min), .hour(hour),
        .day(day), .month(month), .year(year)
    );

    // MUX cho LED 7 đoạn
    reg [5:0] d1, d2, d3;
    always @(*) begin
        if (view_date_mode) begin
            d3 = day;
            d2 = {2'b0, month};
            d1 = year % 100;
        end else begin
            d3 = hour;
            d2 = min;
            d1 = sec;
        end
    end

    seg7_display u_seg (
        .val1(d1), .val2(d2), .val3(d3),
        .hex0(HEX0), .hex1(HEX1), .hex2(HEX2), 
        .hex3(HEX3), .hex4(HEX4), .hex5(HEX5)
    );

    assign LEDR[9]   = set_mode;
    assign LEDR[8]   = view_date_mode;
    assign LEDR[7:1] = 7'b0;
    assign LEDR[0]   = clk_cnt[24];

endmodule