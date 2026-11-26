`default_nettype none

module key_select (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] keys,
    output reg  [2:0] note,
    output reg        playing
);

    reg [7:0] sync0, sync1;

    wire [2:0] pick = sync1[0] ? 3'd0 :
                      sync1[1] ? 3'd1 :
                      sync1[2] ? 3'd2 :
                      sync1[3] ? 3'd3 :
                      sync1[4] ? 3'd4 :
                      sync1[5] ? 3'd5 :
                      sync1[6] ? 3'd6 :
                                 3'd7 ;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync0   <= 8'd0;
            sync1   <= 8'd0;
            note    <= 3'd0;
            playing <= 1'b0;
        end else begin
            sync0   <= keys;
            sync1   <= sync0;
            playing <= |sync1;
            if (!playing || !sync1[note])
                note <= pick;
        end
    end

endmodule
