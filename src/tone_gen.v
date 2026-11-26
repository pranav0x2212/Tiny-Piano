`default_nettype none

module tone_gen (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [2:0] note,
    input  wire       playing,
    output reg        audio
);

    reg [10:0] limit;
    reg [10:0] count;

    always @(*) begin
        case (note)
            3'd0: limit = 11'd1910;
            3'd1: limit = 11'd1702;
            3'd2: limit = 11'd1516;
            3'd3: limit = 11'd1431;
            3'd4: limit = 11'd1275;
            3'd5: limit = 11'd1135;
            3'd6: limit = 11'd1011;
            3'd7: limit = 11'd955;
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 11'd0;
            audio <= 1'b0;
        end else if (!playing) begin
            count <= 11'd0;
            audio <= 1'b0;
        end else if (count >= limit) begin
            count <= 11'd0;
            audio <= ~audio;
        end else begin
            count <= count + 11'd1;
        end
    end

endmodule
