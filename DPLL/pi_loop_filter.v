module pi_loop_filter #(
    parameter WIDTH = 16,
    parameter BASE_FCW = 16'd5243,
    parameter KP = 16'd2,
    parameter KI = 16'd1
)(
    input wire              clk,
    input wire              reset,

    input wire              up,
    input wire              down,

    output reg [WIDTH-1:0]  fcw,
    output wire signed [WIDTH:0] integral_out
);

    reg signed [WIDTH:0] integral;
    reg signed [WIDTH:0] error;
    reg signed [WIDTH:0] correction;
    reg signed [WIDTH:0] new_integral;
    reg signed [WIDTH:0] total;

    assign integral_out = integral;
    always @(posedge clk or posedge reset) begin

        if (reset) begin

            integral <= 0;
            fcw      <= BASE_FCW;

        end

        else begin

            // --------------------------------
            // Convert UP/DOWN into error
            // --------------------------------

            if (up && !down)
                error = 1;

            else if (down && !up)
                error = -1;

            else
                error = 0;


            // --------------------------------
            // Integral calculation
            // --------------------------------

            new_integral = integral + (KI * error);

            integral <= new_integral;


            // --------------------------------
            // PI calculation
            // --------------------------------

            correction = (KP * error) + new_integral;


            // --------------------------------
            // Generate control word
            // --------------------------------

            total = BASE_FCW + correction;

            if (total < 0)
                fcw <= 0;

            else if (total > 65535)
                fcw <= 65535;

            else
                fcw <= total[WIDTH-1:0];

        end

    end

endmodule