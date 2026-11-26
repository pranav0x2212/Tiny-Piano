`default_nettype none

module display (
    input  wire [2:0] note,
    input  wire       playing,
    output wire [6:0] seg
);
    //abcdefg
    assign seg = !playing ? 7'b0000000 :
                 (note == 3'b111) ? 7'b0001101 :   // c (C - next octave) 
                 (note == 3'b110) ? 7'b0011111 :   // b
                 (note == 3'b101) ? 7'b1110111 :   // A
                 (note == 3'b100) ? 7'b1011110 :   // G
                 (note == 3'b011) ? 7'b1000111 :   // F
                 (note == 3'b010) ? 7'b1001111 :   // E 
                 (note == 3'b001) ? 7'b0111101 :   // d 
                                    7'b1001110;    // C
endmodule
