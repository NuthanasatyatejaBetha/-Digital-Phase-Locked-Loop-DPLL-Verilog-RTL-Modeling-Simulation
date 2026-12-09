module digital_pfd (
    input  wire ref_clk,
    input  wire fb_clk,
    input  wire reset,

    output reg  up,
    output reg  down
);

    // Reset both outputs when external reset is active
    // or when both outputs become HIGH.
    wire clear;

    assign clear = reset | (up & down);

    // Reference clock controls UP
    always @(posedge ref_clk or posedge clear) begin
        if (clear)
            up <= 1'b0;
        else
            up <= 1'b1;
    end

    // Feedback clock controls DOWN
    always @(posedge fb_clk or posedge clear) begin
        if (clear)
            down <= 1'b0;
        else
            down <= 1'b1;
    end

endmodulex