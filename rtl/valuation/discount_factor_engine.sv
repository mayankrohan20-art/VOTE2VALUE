
module discount_factor_engine (
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic signed [31:0] discount_rate,

    output logic signed [31:0] discount_factor,
    output logic [2:0] year,
    output logic busy,
    output logic done,
    output logic invalid
);

    localparam logic signed [31:0] Q16_ONE = 32'sd65536;

    typedef enum logic [1:0] {
        IDLE,
        CALCULATE,
        FINISH,
        ERROR
    } state_t;

    state_t state;

    logic [15:0] reciprocal;
    logic [15:0] reciprocal_next;

    logic [32:0] factor_operand;
    logic [32:0] reciprocal_operand;
    logic [32:0] factor_product;

    logic round_up;
    logic [16:0] rounded_factor;

    logic signed [31:0] factor_next;

    logic signed [31:0] rate_denominator;
    logic signed [31:0] divider_quotient;

    logic divider_zero;
    logic divider_overflow;

    // Calculate 1 + discount rate.
    always_comb begin
        rate_denominator = Q16_ONE + discount_rate;
    end

    // Calculate reciprocal.
    q16_divider divider (
        .numerator(Q16_ONE),
        .denominator(rate_denominator),
        .quotient(divider_quotient),
        .divide_by_zero(divider_zero),
        .overflow(divider_overflow)
    );

    // Discount factor multiplication and rounding.
    always_comb begin

        reciprocal_next = divider_quotient[15:0];

        factor_operand = {
            16'd0,
            discount_factor[16:0]
        };

        reciprocal_operand = {
            17'd0,
            reciprocal
        };

        factor_product =
            factor_operand * reciprocal_operand;

        // Round-to-nearest, ties-to-even.
        // Bit 15 is the guard bit.
        // Bits 14:0 provide the sticky information.
        // Bit 16 is the least significant retained bit.
        round_up =
            factor_product[15] &&
            (
                (|factor_product[14:0]) ||
                factor_product[16]
            );

        rounded_factor =
            factor_product[32:16] + {16'd0, round_up};

        factor_next = {
            15'd0,
            rounded_factor
        };

    end

    // Five-year discount factor FSM.
    always_ff @(posedge clk) begin

        if (rst) begin
            state           <= IDLE;
            discount_factor <= Q16_ONE;
            reciprocal      <= 16'd0;
            year            <= 3'd0;
            busy            <= 1'b0;
            done            <= 1'b0;
            invalid         <= 1'b0;
        end

        else begin

            done <= 1'b0;

            case (state)

                IDLE: begin

                    busy <= 1'b0;

                    if (start) begin

                        year            <= 3'd0;
                        discount_factor <= Q16_ONE;
                        invalid         <= 1'b0;

                        if (
                            discount_rate <= 32'sd0 ||
                            rate_denominator <= 32'sd0 ||
                            divider_zero ||
                            divider_overflow ||
                            divider_quotient <= 32'sd0 ||
                            divider_quotient >= Q16_ONE
                        ) begin

                            state <= ERROR;

                        end
                        else begin

                            reciprocal <= reciprocal_next;
                            busy       <= 1'b1;
                            state      <= CALCULATE;

                        end
                    end
                end

                CALCULATE: begin

                    discount_factor <= factor_next;
                    year            <= year + 3'd1;

                    if (year == 3'd4)
                        state <= FINISH;

                end

                FINISH: begin

                    busy  <= 1'b0;
                    done  <= 1'b1;
                    state <= IDLE;

                end

                ERROR: begin

                    busy    <= 1'b0;
                    invalid <= 1'b1;
                    state   <= IDLE;

                end

                default: begin

                    state <= IDLE;
                    busy  <= 1'b0;

                end

            endcase
        end
    end

endmodule
