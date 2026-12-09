`timescale 1ns/1ps

module dpll_tb;

    reg sys_clk;
    reg ref_clk;
    reg reset;

    wire up;
    wire down;
    wire [15:0] fcw;
    wire nco_clk;
    wire signed [16:0] integral_out;

    // Device under test
    dpll_top uut (
        .sys_clk     (sys_clk),
        .ref_clk     (ref_clk),
        .reset       (reset),
        .up          (up),
        .down        (down),
        .fcw         (fcw),
        .nco_clk     (nco_clk),
        .integral_out(integral_out)
    );

    // 100 MHz system clock: 10 ns period
    initial begin
        sys_clk = 1'b0;
        forever #5 sys_clk = ~sys_clk;
    end

    // 10 MHz reference clock: 100 ns period
    initial begin
        ref_clk = 1'b0;
        forever #50 ref_clk = ~ref_clk;
    end

    // Reset and run
    initial begin
        reset = 1'b1;

        #100;
        reset = 1'b0;

        // Observe the loop for 20 us
        #200000;

        $finish;
    end

    // Print key signals
    initial begin
        $monitor(
            "t=%0t ns reset=%b ref=%b fb=%b UP=%b DOWN=%b FCW=%d integral=%d",
            $time, reset, ref_clk, nco_clk,
            up, down, fcw, integral_out
        );
    end

endmodule