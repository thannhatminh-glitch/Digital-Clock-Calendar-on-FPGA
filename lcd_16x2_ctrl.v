// ============================================================
// lcd_16x2_ctrl.v - PHIÊN BẢN HIỂN THỊ NĂM 4 CHỮ SỐ (VD: 2026)
// ============================================================
module lcd_16x2_ctrl (
    input  wire        clk,      // 50 MHz
    input  wire        rst_n,
    input  wire [4:0]  hour, day,
    input  wire [5:0]  min, sec,
    input  wire [3:0]  month,
    input  wire [11:0] year,     // Nhận giá trị năm đầy đủ (VD: 2026)
    output reg         lcd_rs,   
    output reg         lcd_rw,   
    output reg         lcd_en,   
    output reg  [7:0]  lcd_data
);

    // --- BỘ ĐẾM THỜI GIAN (2ms mỗi tick để cực kỳ an toàn) ---
    reg [19:0] delay_cnt;
    reg        lcd_tick;
    reg [7:0]  warmup_cnt;
    reg        is_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_cnt <= 0;
            lcd_tick  <= 0;
            warmup_cnt <= 0;
            is_ready   <= 0;
        end else begin
            if (delay_cnt == 100_000) begin // 2ms tại 50MHz
                delay_cnt <= 0;
                lcd_tick  <= 1;
                if (!is_ready) begin
                    if (warmup_cnt == 100) is_ready <= 1; // Chờ 200ms khởi động
                    else warmup_cnt <= warmup_cnt + 1;
                end
            end else begin
                delay_cnt <= delay_cnt + 1;
                lcd_tick  <= 0;
            end
        end
    end

    // --- CHUYỂN ĐỔI ASCII (4 CHỮ SỐ CHO NĂM) ---
    function [7:0] to_ascii;
        input [11:0] val; // Mở rộng bit để tính toán năm
        begin to_ascii = (val % 10) + 8'h30; end
    endfunction

    // Tách các chữ số của năm
    wire [7:0] y_1000 = to_ascii(year / 1000);     // Chữ số 2
    wire [7:0] y_100  = to_ascii(year / 100);      // Chữ số 0
    wire [7:0] y_10   = to_ascii(year / 10);       // Chữ số 2
    wire [7:0] y_1    = to_ascii(year);            // Chữ số 6

    // --- STATE MACHINE ĐIỀU KHIỂN ---
    reg [5:0] state;
    reg [1:0] phase;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= 0; phase <= 0;
            lcd_rs <= 0; lcd_rw <= 0; lcd_en <= 0; lcd_data <= 0;
        end else if (is_ready && lcd_tick) begin
            case (phase)
                0: begin // SETUP DATA
                    lcd_en <= 0;
                    case (state)
                        // 1. KHỞI TẠO
                        0:  begin lcd_rs <= 0; lcd_data <= 8'h38; end
                        1:  begin lcd_rs <= 0; lcd_data <= 8'h38; end
                        2:  begin lcd_rs <= 0; lcd_data <= 8'h0C; end
                        3:  begin lcd_rs <= 0; lcd_data <= 8'h01; end // Clear
                        4:  begin lcd_rs <= 0; lcd_data <= 8'h06; end
                        
                        // 2. DÒNG 1: "Time: HH:MM:SS"
                        5:  begin lcd_rs <= 0; lcd_data <= 8'h80; end
                        6:  begin lcd_rs <= 1; lcd_data <= "T"; end
                        7:  begin lcd_rs <= 1; lcd_data <= "i"; end
                        8:  begin lcd_rs <= 1; lcd_data <= "m"; end
                        9:  begin lcd_rs <= 1; lcd_data <= "e"; end
                        10: begin lcd_rs <= 1; lcd_data <= ":"; end
                        11: begin lcd_rs <= 1; lcd_data <= " "; end
                        12: begin lcd_rs <= 1; lcd_data <= to_ascii(hour/10); end
                        13: begin lcd_rs <= 1; lcd_data <= to_ascii(hour); end
                        14: begin lcd_rs <= 1; lcd_data <= ":"; end
                        15: begin lcd_rs <= 1; lcd_data <= to_ascii(min/10); end
                        16: begin lcd_rs <= 1; lcd_data <= to_ascii(min); end
                        17: begin lcd_rs <= 1; lcd_data <= ":"; end
                        18: begin lcd_rs <= 1; lcd_data <= to_ascii(sec/10); end
                        19: begin lcd_rs <= 1; lcd_data <= to_ascii(sec); end

                        // 3. DÒNG 2: "Date: DD/MM/YYYY"
                        20: begin lcd_rs <= 0; lcd_data <= 8'hC0; end
                        21: begin lcd_rs <= 1; lcd_data <= "D"; end
                        22: begin lcd_rs <= 1; lcd_data <= "a"; end
                        23: begin lcd_rs <= 1; lcd_data <= "t"; end
                        24: begin lcd_rs <= 1; lcd_data <= "e"; end
                        25: begin lcd_rs <= 1; lcd_data <= ":"; end
                        26: begin lcd_rs <= 1; lcd_data <= " "; end
                        27: begin lcd_rs <= 1; lcd_data <= to_ascii(day/10); end
                        28: begin lcd_rs <= 1; lcd_data <= to_ascii(day); end
                        29: begin lcd_rs <= 1; lcd_data <= "/"; end
                        30: begin lcd_rs <= 1; lcd_data <= to_ascii(month/10); end
                        31: begin lcd_rs <= 1; lcd_data <= to_ascii(month); end
                        32: begin lcd_rs <= 1; lcd_data <= "/"; end
                        
                        // HIỂN THỊ 4 SỐ NĂM TẠI ĐÂY
                        33: begin lcd_rs <= 1; lcd_data <= y_1000; end // Số nghìn
                        34: begin lcd_rs <= 1; lcd_data <= y_100;  end // Số trăm
                        35: begin lcd_rs <= 1; lcd_data <= y_10;   end // Số chục
                        36: begin lcd_rs <= 1; lcd_data <= y_1;    end // Số đơn vị
                        
                        default: begin lcd_rs <= 0; lcd_data <= 8'h80; end
                    endcase
                    phase <= 1;
                end
                
                1: begin // ENABLE HIGH
                    lcd_en <= 1;
                    phase <= 2;
                end
                
                2: begin // ENABLE LOW (LATCH)
                    lcd_en <= 0;
                    phase <= 0;
                    // Nếu đã chạy xong chữ số cuối cùng của năm (state 36), quay lại cập nhật Dòng 1 (state 5)
                    if (state == 36) state <= 5; 
                    else state <= state + 1;
                end
            endcase
        end
    end
endmodule