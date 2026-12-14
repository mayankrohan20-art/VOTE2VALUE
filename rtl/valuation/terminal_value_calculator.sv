
module terminal_value_calculator (
    input  logic signed [31:0] final_fcf,
    input  logic signed [31:0] growth_rate,
    input  logic signed [31:0] discount_rate,

    output logic signed [31:0] terminal_value,
    output logic invalid,
    output logic overflow
);

    logic signed [32:0] one_plus_growth_wide;
    logic signed [32:0] rate_spread_wide;

    logic signed [31:0] one_plus_growth;
    logic signed [31:0] rate_spread;

    logic signed [63:0] numerator_product;
    logic signed [63:0] numerator_wide;

    logic signed [31:0] numerator_q16;

    logic signed [31:0] divider_quotient;
    logic divider_zero;
    logic divider_overflow;

    logic invalid_inputs;
    logic numerator_overflow;

    // Calculate (1 + g) and (r - g).
    always_comb begin

        one_plus_growth_wide =
            {growth_rate[31], growth_rate} + 33'sd65536;

        rate_spread_wide =
            {discount_rate[31], discount_rate} -
            {growth_rate[31], growth_rate};

        one_plus_growth = one_plus_growth_wide[31:0];
        rate_spread = rate_spread_wide[31:0];

    end

    // Calculate FCF5 * (1 + g).
    always_comb begin

        numerator_product =
            $signed(final_fcf) * $signed(one_plus_growth);

        numerator_wide = numerator_product >>> 16;

        numerator_q16 = 32'sd0;
        numerator_overflow = 1'b0;

        if (numerator_wide > 64'sd2147483647) begin
            numerator_q16 = 32'sh7FFFFFFF;
            numerator_overflow = 1'b1;
        end
        else if (numerator_wide < -64'sd2147483648) begin
            numerator_q16 = 32'sh80000000;
            numerator_overflow = 1'b1;
        end
        else begin
            numerator_q16 = numerator_wide[31:0];
        end

    end

    // Divide numerator by (r - g).
    q16_divider divider (
        .numerator(numerator_q16),
        .denominator(rate_spread),
        .quotient(divider_quotient),
        .divide_by_zero(divider_zero),
        .overflow(divider_overflow)
    );

    // Validate inputs and select output.
    always_comb begin

        invalid_inputs =
            (final_fcf < 32'sd0) ||
            (growth_rate < 32'sd0) ||
            (discount_rate <= growth_rate) ||
            (one_plus_growth_wide > 33'sd2147483647) ||
            (one_plus_growth_wide < -33'sd2147483648) ||
            (rate_spread_wide > 33'sd2147483647) ||
            (rate_spread_wide < -33'sd2147483648) ||
            (rate_spread_wide <= 33'sd0);

        invalid = 1'b0;
        overflow = 1'b0;
        terminal_value = 32'sd0;

        if (invalid_inputs || divider_zero) begin
            invalid = 1'b1;
        end
        else if (numerator_overflow || divider_overflow) begin

            overflow = 1'b1;

            if (divider_overflow)
                terminal_value = divider_quotient;
            else if (numerator_wide < 64'sd0)
                terminal_value = 32'sh80000000;
            else
                terminal_value = 32'sh7FFFFFFF;

        end
        else begin
            terminal_value = divider_quotient;
        end

    end

endmodule
