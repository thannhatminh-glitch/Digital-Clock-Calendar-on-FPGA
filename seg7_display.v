module seg7_display (
    input  wire [5:0]  val1, val2, val3,
    output wire [6:0]  hex0, hex1, hex2, hex3, hex4, hex5
);
    assign hex0 = bcd_to_seg(val1 % 10);
    assign hex1 = bcd_to_seg(val1 / 10);
    assign hex2 = bcd_to_seg(val2 % 10);
    assign hex3 = bcd_to_seg(val2 / 10);
    assign hex4 = bcd_to_seg(val3 % 10);
    assign hex5 = bcd_to_seg(val3 / 10);

    function [6:0] bcd_to_seg;
        input [3:0] bcd;
        case (bcd)
            4'd0: bcd_to_seg = 7'b1000000;
            4'd1: bcd_to_seg = 7'b1111001;
            4'd2: bcd_to_seg = 7'b0100100;
            4'd3: bcd_to_seg = 7'b0110000;
            4'd4: bcd_to_seg = 7'b0011001;
            4'd5: bcd_to_seg = 7'b0010010;
            4'd6: bcd_to_seg = 7'b0000010;
            4'd7: bcd_to_seg = 7'b1111000;
            4'd8: bcd_to_seg = 7'b0000000;
            4'd9: bcd_to_seg = 7'b0010000;
            default: bcd_to_seg = 7'b1111111;
        endcase
    endfunction
endmodule