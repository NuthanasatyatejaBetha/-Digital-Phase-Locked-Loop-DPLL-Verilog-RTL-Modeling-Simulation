module dpll_top (
    input  wire        sys_clk,
    input  wire        ref_clk,
    input  wire        reset,

    output wire        up,
    output wire        down,
    output wire [15:0] fcw,
    output wire        nco_clk,
    output wire signed [16:0] integral_out
);

    // Block 1: Phase/Frequency Detector
    digital_pfd u_pfd (
        .ref_clk (ref_clk),
        .fb_clk  (nco_clk),
        .reset   (reset),
        .up      (up),
        .down    (down)
    );

    // Block 2: Digital PI Loop Filter
    pi_loop_filter #(
        .WIDTH    (16),
        .BASE_FCW (16'd5243),
        .KP       (16'd2),
        .KI       (16'd1)
    ) u_pi (
        .clk         (sys_clk),
        .reset       (reset),
        .up          (up),
        .down        (down),
        .fcw         (fcw),
        .integral_out(integral_out)
    );

    // Block 3: Numerically Controlled Oscillator
    nco #(
        .PHASE_WIDTH (16)
    ) u_nco (
        .sys_clk (sys_clk),
        .reset   (reset),
        .fcw     (fcw),
        .nco_clk (nco_clk)
    );

endmodule