
module dcf_accumulator (
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic fcf_valid,
    input  logic signed [31:0] free_cash_flow,
    input  logic signed [31:0] discount_factor,

    output logic signed [31:0] present_value,
    output logic [2:0] year,
    output logic busy,
    output logic done,
    output logic invalid
);

    localparam logic signed [31:0] MAX_Q16 = 32'sh7FFFFFFF;
    localparam logic signed [31:0] MIN_Q16 = 32'sh80000000;

    typedef enum logic [1:0] {
        IDLE,
        ACCUMULATE,
        FINISH
    } state_t;

    state_t state;

    // Full-width multiplication.
    logic signed [63:0] multiplication_product;
    logic signed [63:0] discounted_fcf_wide;

    // Discounted FCF after Q16.16 scaling.
    logic signed [31:0] discounted_fcf;

    // Extended accumulator arithmetic.
    logic signed [63:0] accumulator_extended;
    logic signed [63:0] discounted_extended;
    logic signed [63:0] accumulation_result;

    logic signed [31:0] next_present_value;

    logic multiplication_overflow;
    logic accumulation_overflow;

    // Calculate discounted free cash flow.
    always_comb begin

        multiplication_product =
            free_cash_flow * discount_factor;

        discounted_fcf_wide =
            multiplication_product >>> 16;

        multiplication_overflow = 1'b0;
        discounted_fcf = 32'sd0;

        if (discounted_fcf_wide > 64'sd2147483647) begin
            discounted_fcf = MAX_Q16;
            multiplication_overflow = 1'b1;
        end
        else if (discounted_fcf_wide < -64'sd2147483648) begin
            discounted_fcf = MIN_Q16;
            multiplication_overflow = 1'b1;
        end
        else begin
            discounted_fcf = discounted_fcf_wide[31:0];
        end

    end

    // Calculate accumulated present value.
    always_comb begin

        accumulator_extended = {
            {32{present_value[31]}},
            present_value
        };

        discounted_extended = {
            {32{discounted_fcf[31]}},
            discounted_fcf
        };

        accumulation_result =
            accumulator_extended + discounted_extended;

        accumulation_overflow = 1'b0;
        next_present_value = 32'sd0;

        if (accumulation_result > 64'sd2147483647) begin
            next_present_value = MAX_Q16;
            accumulation_overflow = 1'b1;
        end
        else if (accumulation_result < -64'sd2147483648) begin
            next_present_value = MIN_Q16;
            accumulation_overflow = 1'b1;
        end
        else begin
            next_present_value = accumulation_result[31:0];
        end

    end

    // Sequential five-year accumulator.
    always_ff @(posedge clk) begin

        if (rst) begin
            state         <= IDLE;
            present_value <= 32'sd0;
            year          <= 3'd0;
            busy          <= 1'b0;
            done          <= 1'b0;
            invalid       <= 1'b0;
        end

        else begin

            done <= 1'b0;

            case (state)

                IDLE: begin

                    busy <= 1'b0;

                    if (start) begin
                        present_value <= 32'sd0;
                        year          <= 3'd0;
                        invalid       <= 1'b0;
                        busy          <= 1'b1;
                        state         <= ACCUMULATE;
                    end

                end

                ACCUMULATE: begin

                    if (fcf_valid) begin

                        present_value <= next_present_value;
                        year <= year + 3'd1;

                        if (multiplication_overflow ||
                            accumulation_overflow) begin
                            invalid <= 1'b1;
                        end

                        if (year == 3'd4) begin
                            state <= FINISH;
                        end

                    end

                end

                FINISH: begin

                    busy  <= 1'b0;
                    done  <= 1'b1;
                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;
                    busy  <= 1'b0;

                end

            endcase
        end
    end

endmodule
