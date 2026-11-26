`default_nettype none

module tt_um_pranav0x2212_tiny_piano (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire       clk,
    input  wire       rst_n
);

    wire [2:0] note;
    wire       playing;
    wire       audio;
    wire [6:0] seg;

    key_select key_select_i (
        .clk     (clk),
        .rst_n   (rst_n),
        .keys    (ui_in),
        .note    (note),
        .playing (playing)
    );

    tone_gen tone_gen_i (
        .clk     (clk),
        .rst_n   (rst_n),
        .note    (note),
        .playing (playing),
        .audio   (audio)
    );

    display display_i (
        .note    (note),
        .playing (playing),
        .seg     (seg)
    );

    assign uo_out = {audio, seg};

endmodule
