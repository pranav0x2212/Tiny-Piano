`default_nettype none

module display (
    input  wire [2:0] note,
    input  wire       playing,
    output wire [6:0] seg
);

    assign seg = !playing ? 7'b0000000 :
                 (note == 3'd0) ? 7'b0111001 :
                 (note == 3'd1) ? 7'b1011110 :
                 (note == 3'd2) ? 7'b1111001 :
                 (note == 3'd3) ? 7'b1110001 :
                 (note == 3'd4) ? 7'b0111101 :
                 (note == 3'd5) ? 7'b1110111 :
                 (note == 3'd6) ? 7'b1111100 :
                                  7'b1011000 ;

endmodule
