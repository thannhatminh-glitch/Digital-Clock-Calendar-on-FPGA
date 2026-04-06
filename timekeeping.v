module timekeeping (
    input  wire        clk,
    input  wire        clk_1hz_p,
    input  wire        rst_n,
    input  wire        set_mode,
    input  wire [2:0]  set_field,
    input  wire        inc_pulse,
    input  wire        dec_pulse,
    output reg  [5:0]  sec, min,
    output reg  [4:0]  hour, day,
    output reg  [3:0]  month,
    output reg  [11:0] year
);
    // Tính số ngày tối đa trong tháng (bao gồm năm nhuận)
    wire [4:0] max_day = (month == 4 || month == 6 || month == 9 || month == 11) ? 5'd30 :
                         (month == 2) ? (((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) ? 5'd29 : 5'd28) : 5'd31;

    // Giá trị khởi tạo khi nạp mạch hoặc Reset
    initial begin
        sec = 0; min = 0; hour = 0;
        day = 5'd1; month = 4'd1; year = 12'd2026;
    end

    always @(posedge clk) begin
        if (set_mode) begin
            // CHẾ ĐỘ CHỈNH
            if (inc_pulse) begin
                case (set_field)
                    3'd0: sec   <= (sec >= 59) ? 0 : sec + 1;
                    3'd1: min   <= (min >= 59) ? 0 : min + 1;
                    3'd2: hour  <= (hour >= 23) ? 0 : hour + 1;
                    3'd3: day   <= (day >= max_day) ? 1 : day + 1;
                    3'd4: month <= (month >= 12) ? 1 : month + 1;
                    3'd5: year  <= (year >= 2099) ? 2000 : year + 1;
                endcase
            end else if (dec_pulse) begin
                case (set_field)
                    3'd0: sec   <= (sec == 0) ? 59 : sec - 1;
                    3'd1: min   <= (min == 0) ? 59 : min - 1;
                    3'd2: hour  <= (hour == 0) ? 23 : hour - 1;
                    3'd3: day   <= (day <= 1) ? max_day : day - 1;
                    3'd4: month <= (month <= 1) ? 12 : month - 1;
                    3'd5: year  <= (year <= 2000) ? 2099 : year - 1;
                endcase
            end
        end else if (clk_1hz_p) begin
            // CHẾ ĐỘ CHẠY TỰ ĐỘNG
            if (sec >= 59) begin
                sec <= 0;
                if (min >= 59) begin
                    min <= 0;
                    if (hour >= 23) begin
                        hour <= 0;
                        if (day >= max_day) begin
                            day <= 1;
                            if (month >= 12) begin month <= 1; year <= year + 1; end
                            else month <= month + 1;
                        end else day <= day + 1;
                    end else hour <= hour + 1;
                end else min <= min + 1;
            end else sec <= sec + 1;
        end
    end
endmodule