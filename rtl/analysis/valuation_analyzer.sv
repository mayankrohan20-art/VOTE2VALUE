
module valuation_analyzer (
    input  logic signed [31:0] market_price,
    input  logic signed [31:0] intrinsic_value,

    output logic signed [31:0] premium_discount_pct,
    output logic [1:0] valuation_status,
    output logic invalid,
    output logic overflow
);

    localparam logic signed [31:0] Q16_TEN_PERCENT =
        32'sd6554;

    localparam logic signed [31:0] Q16_HUNDRED =
        32'sd6553600;

    localparam logic [1:0] UNDERVALUED = 2'b00;
    localparam logic [1:0] FAIRLY_VALUED = 2'b01;
    localparam logic [1:0] OVERVALUED = 2'b10;

    logic signed [32:0] price_difference_wide;
    logic signed [31:0] price_difference;

    logic signed [31:0] ratio;
    logic ratio_zero;
    logic ratio_overflow;

    logic signed [63:0] percentage_product;
    logic signed [63:0] percentage_wide;

    q16_divider ratio_divider (
        .numerator(price_difference),
        .denominator(intrinsic_value),
        .quotient(ratio),
        .divide_by_zero(ratio_zero),
        .overflow(ratio_overflow)
    );

    always_comb begin

        // Difference between market and intrinsic value.
        price_difference_wide =
            {market_price[31], market_price} -
            {intrinsic_value[31], intrinsic_value};

        price_difference = price_difference_wide[31:0];

        // Convert fractional premium/discount into percentage.
        percentage_product =
            $signed(ratio) * $signed(Q16_HUNDRED);

        percentage_wide = percentage_product >>> 16;

        premium_discount_pct = 32'sd0;
        valuation_status = FAIRLY_VALUED;
        invalid = 1'b0;
        overflow = 1'b0;

        // Reject invalid input values.
        if (market_price < 32'sd0 ||
            intrinsic_value <= 32'sd0) begin

            invalid = 1'b1;

        end else if (
            price_difference_wide > 33'sd2147483647 ||
            price_difference_wide < -33'sd2147483648 ||
            ratio_zero
        ) begin

            invalid = 1'b1;

        end else if (ratio_overflow ||
                     percentage_wide > 64'sd2147483647 ||
                     percentage_wide < -64'sd2147483648) begin

            overflow = 1'b1;

        end else begin

            premium_discount_pct = percentage_wide[31:0];

            if (ratio < -Q16_TEN_PERCENT)
                valuation_status = UNDERVALUED;

            else if (ratio > Q16_TEN_PERCENT)
                valuation_status = OVERVALUED;

            else
                valuation_status = FAIRLY_VALUED;

        end
    end

endmodule
