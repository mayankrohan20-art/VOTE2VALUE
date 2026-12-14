
module dcf_engine (
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic signed [31:0] fcf_1,
    input  logic signed [31:0] fcf_2,
    input  logic signed [31:0] fcf_3,
    input  logic signed [31:0] fcf_4,
    input  logic signed [31:0] fcf_5,

    input  logic signed [31:0] discount_rate,
    input  logic signed [31:0] growth_rate,

    output logic signed [31:0] intrinsic_value,
    output logic busy,
    output logic done,
    output logic invalid
);

    localparam logic signed [31:0] Q16_ONE = 32'sd65536;

    typedef enum logic [2:0] {
        IDLE,
        FORECAST,
        TERMINAL,
        TERMINAL_DISCOUNT,
        FINISH,
        ERROR
    } state_t;

    state_t state;

    // Rate arithmetic uses 33 bits to detect overflow.
    logic signed [32:0] rate_denominator_wide;
    logic signed [32:0] terminal_denominator_wide;
    logic signed [32:0] one_plus_growth_wide;

    logic signed [31:0] rate_denominator;
    logic signed [31:0] terminal_denominator;
    logic signed [31:0] one_plus_growth;

    // Discount factor generation.
    logic signed [31:0] reciprocal;
    logic signed [31:0] discount_factor;
    logic signed [31:0] terminal_discount_factor;

    logic signed [63:0] df_product;
    logic signed [63:0] df_next_wide;
    logic signed [31:0] df_next;

    logic signed [31:0] reciprocal_quotient;
    logic reciprocal_zero;
    logic reciprocal_overflow;

    // Forecast cash-flow processing.
    logic signed [31:0] selected_fcf;
    logic [2:0] year;

    logic signed [63:0] fcf_product;
    logic signed [63:0] discounted_fcf_wide;
    logic signed [63:0] pv_sum_wide;

    logic signed [31:0] pv_forecast;

    // Terminal value calculation.
    logic signed [63:0] terminal_product;
    logic signed [63:0] terminal_numerator_wide;
    logic signed [31:0] terminal_numerator;
    logic signed [31:0] terminal_value;

    logic signed [31:0] terminal_quotient;
    logic terminal_zero;
    logic terminal_overflow;

    // Final intrinsic value.
    logic signed [63:0] terminal_discount_product;
    logic signed [63:0] discounted_terminal_wide;
    logic signed [63:0] final_value_wide;

    logic arithmetic_overflow;
    logic invalid_rates;

    // --------------------------------------------------
    // Divider 1: reciprocal discount factor
    // reciprocal = 1 / (1 + discount_rate)
    // --------------------------------------------------

    q16_divider reciprocal_divider (
        .numerator(Q16_ONE),
        .denominator(rate_denominator),
        .quotient(reciprocal_quotient),
        .divide_by_zero(reciprocal_zero),
        .overflow(reciprocal_overflow)
    );

    // --------------------------------------------------
    // Divider 2: terminal value
    // TV = FCF5 * (1 + g) / (r - g)
    // --------------------------------------------------

    q16_divider terminal_divider (
        .numerator(terminal_numerator),
        .denominator(terminal_denominator),
        .quotient(terminal_quotient),
        .divide_by_zero(terminal_zero),
        .overflow(terminal_overflow)
    );

    // --------------------------------------------------
    // Combinational arithmetic
    // --------------------------------------------------

    always_comb begin

        rate_denominator_wide =
            {discount_rate[31], discount_rate} + 33'sd65536;

        terminal_denominator_wide =
            {discount_rate[31], discount_rate} -
            {growth_rate[31], growth_rate};

        one_plus_growth_wide =
            {growth_rate[31], growth_rate} + 33'sd65536;

        rate_denominator = rate_denominator_wide[31:0];
        terminal_denominator = terminal_denominator_wide[31:0];
        one_plus_growth = one_plus_growth_wide[31:0];

        // Select the forecast cash flow.
        case (year)
            3'd0: selected_fcf = fcf_1;
            3'd1: selected_fcf = fcf_2;
            3'd2: selected_fcf = fcf_3;
            3'd3: selected_fcf = fcf_4;
            3'd4: selected_fcf = fcf_5;
            default: selected_fcf = 32'sd0;
        endcase

        // Generate the next discount factor.
        df_product =
            $signed(discount_factor) * $signed(reciprocal);

        df_next_wide = df_product >>> 16;
        df_next = df_next_wide[31:0];

        // Present value of the selected FCF.
        fcf_product =
            $signed(selected_fcf) * $signed(discount_factor);

        discounted_fcf_wide = fcf_product >>> 16;

        pv_sum_wide =
            {{32{pv_forecast[31]}}, pv_forecast} +
            discounted_fcf_wide;

        // Terminal value numerator.
        terminal_product =
            $signed(fcf_5) * $signed(one_plus_growth);

        terminal_numerator_wide = terminal_product >>> 16;
        terminal_numerator = terminal_numerator_wide[31:0];

        // Discount terminal value using DF5.
        terminal_discount_product =
            $signed(terminal_value) *
            $signed(terminal_discount_factor);

        discounted_terminal_wide =
            terminal_discount_product >>> 16;

        final_value_wide =
            {{32{pv_forecast[31]}}, pv_forecast} +
            discounted_terminal_wide;

        // Validate input rates.
        invalid_rates =
            (discount_rate <= 32'sd0) ||
            (growth_rate < 32'sd0) ||
            (discount_rate <= growth_rate) ||
            (rate_denominator_wide <= 33'sd0) ||
            (rate_denominator_wide > 33'sd2147483647) ||
            (terminal_denominator_wide <= 33'sd0) ||
            (terminal_denominator_wide > 33'sd2147483647) ||
            (one_plus_growth_wide > 33'sd2147483647);

        // Detect arithmetic overflow.
        arithmetic_overflow =
            (df_next_wide > 64'sd2147483647) ||
            (df_next_wide < -64'sd2147483648) ||
            (pv_sum_wide > 64'sd2147483647) ||
            (pv_sum_wide < -64'sd2147483648) ||
            (terminal_numerator_wide > 64'sd2147483647) ||
            (terminal_numerator_wide < -64'sd2147483648) ||
            (final_value_wide > 64'sd2147483647) ||
            (final_value_wide < -64'sd2147483648);
    end

    // --------------------------------------------------
    // Sequential control
    // --------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin
            state <= IDLE;

            reciprocal <= 32'sd0;
            discount_factor <= Q16_ONE;
            terminal_discount_factor <= 32'sd0;

            pv_forecast <= 32'sd0;
            terminal_value <= 32'sd0;
            intrinsic_value <= 32'sd0;

            year <= 3'd0;

            busy <= 1'b0;
            done <= 1'b0;
            invalid <= 1'b0;

        end else begin

            done <= 1'b0;

            case (state)

                IDLE: begin
                    busy <= 1'b0;

                    if (start) begin

                        intrinsic_value <= 32'sd0;
                        pv_forecast <= 32'sd0;
                        terminal_value <= 32'sd0;

                        discount_factor <= Q16_ONE;
                        terminal_discount_factor <= 32'sd0;

                        year <= 3'd0;
                        invalid <= 1'b0;

                        if (
                            invalid_rates ||
                            fcf_1 < 32'sd0 ||
                            fcf_2 < 32'sd0 ||
                            fcf_3 < 32'sd0 ||
                            fcf_4 < 32'sd0 ||
                            fcf_5 < 32'sd0 ||
                            reciprocal_zero ||
                            reciprocal_overflow ||
                            reciprocal_quotient <= 32'sd0 ||
                            reciprocal_quotient >= Q16_ONE
                        ) begin
                            state <= ERROR;
                        end else begin
                            reciprocal <= reciprocal_quotient;

                            // FCF1 must use DF1.
                            discount_factor <= reciprocal_quotient;

                            busy <= 1'b1;
                            state <= FORECAST;
                        end
                    end
                end

                FORECAST: begin

                    if (arithmetic_overflow) begin
                        state <= ERROR;
                    end else begin

                        pv_forecast <= pv_sum_wide[31:0];

                        if (year == 3'd4) begin

                            // Save DF5 for terminal value.
                            terminal_discount_factor <= discount_factor;

                            state <= TERMINAL;

                        end else begin

                            // Advance to the next year's factor.
                            discount_factor <= df_next;
                            year <= year + 3'd1;

                        end
                    end
                end

                TERMINAL: begin

                    if (
                        terminal_zero ||
                        terminal_overflow ||
                        terminal_numerator_wide > 64'sd2147483647 ||
                        terminal_numerator_wide < -64'sd2147483648 ||
                        terminal_quotient < 32'sd0
                    ) begin
                        state <= ERROR;
                    end else begin

                        terminal_value <= terminal_quotient;
                        state <= TERMINAL_DISCOUNT;

                    end
                end

                TERMINAL_DISCOUNT: begin

                    if (
                        final_value_wide > 64'sd2147483647 ||
                        final_value_wide < -64'sd2147483648
                    ) begin
                        state <= ERROR;
                    end else begin

                        intrinsic_value <= final_value_wide[31:0];
                        state <= FINISH;

                    end
                end

                FINISH: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                    state <= IDLE;
                end

                ERROR: begin
                    busy <= 1'b0;
                    invalid <= 1'b1;
                    intrinsic_value <= 32'sd0;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    busy <= 1'b0;
                    invalid <= 1'b1;
                end

            endcase
        end
    end

endmodule
