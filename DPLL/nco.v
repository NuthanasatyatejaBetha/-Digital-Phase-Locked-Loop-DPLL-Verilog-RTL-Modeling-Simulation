module nco #(
    parameter PHASE_WIDTH = 16
)(
    input  wire                    sys_clk,
    input  wire                    reset,
    input  wire [PHASE_WIDTH-1:0]  fcw,

    output wire                    nco_clk
);

    // Phase accumulator
    reg [PHASE_WIDTH-1:0] phase_acc;

    // Phase accumulator
    always @(posedge sys_clk or posedge reset) begin

        if (reset)
            phase_acc <= 0;

        else
            phase_acc <= phase_acc + fcw;

    end

    // MSB generates the NCO square-wave output
    assign nco_clk = phase_acc[PHASE_WIDTH-1];

endmodule