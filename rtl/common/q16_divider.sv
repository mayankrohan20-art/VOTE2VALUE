
module q16_divider (
    input  logic signed [31:0] numerator,
    input  logic signed [31:0] denominator,
    output logic signed [31:0] quotient,
    output logic divide_by_zero,
    output logic overflow
);

    logic signed [63:0] numerator_extended;
    logic signed [63:0] denominator_extended;
    logic signed [63:0] scaled_numerator;
    logic signed [63:0] quotient_wide;

    always_comb begin
        numerator_extended = {
            {32{numerator[31]}}, numerator
        };

        denominator_extended = {
            {32{denominator[31]}}, denominator
        };

        scaled_numerator = 64'sd0;
        quotient_wide = 64'sd0;
        quotient = 32'sd0;
        divide_by_zero = 1'b0;
        overflow = 1'b0;

        if (denominator == 32'sd0) begin
            divide_by_zero = 1'b1;
        end
        else begin
            scaled_numerator =
                numerator_extended <<< 16;

            quotient_wide =
                scaled_numerator / denominator_extended;

            if (quotient_wide > 64'sd2147483647) begin
                quotient = 32'sh7FFFFFFF;
                overflow = 1'b1;
            end
            else if (quotient_wide < -64'sd2147483648) begin
                quotient = 32'sh80000000;
                overflow = 1'b1;
            end
            else begin
                quotient = quotient_wide[31:0];
            end
        end
    end

endmodule
