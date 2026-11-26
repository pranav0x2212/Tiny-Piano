`default_nettype none

module key_select (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] keys,
    output wire [2:0] note,
    output wire       playing
);
    
    assign playing = |keys;
    
    assign note = keys[0] ? 3'b111 : // High C
                  keys[1] ? 3'b110 : // B
                  keys[2] ? 3'b101 : // A
                  keys[3] ? 3'b100 : // G
                  keys[4] ? 3'b011 : // F
                  keys[5] ? 3'b010 : // E
                  keys[6] ? 3'b001 : // D
                            3'b000 ; // C

endmodule