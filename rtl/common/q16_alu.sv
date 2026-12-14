module q16_alu (
    input  vote2value_pkg::q16_t a,
    input  vote2value_pkg::q16_t b,
    input  vote2value_pkg::q16_op_t operation,

    output logic signed [31:0] result,
    output logic overflow
);

    logic signed [63:0] a_extended;
    logic signed [63:0] b_extended;
    logic signed [63:0] wide_result;
    logic signed [63:0] scaled_result;

    always_comb begin

        a_extended   = {{32{a[31]}}, a};
        b_extended   = {{32{b[31]}}, b};

        wide_result  = 64'sd0;
        scaled_result = 64'sd0;
        result       = 32'sd0;
        overflow     = 1'b0;

        case (operation)

            vote2value_pkg::Q16_ADD: begin
                wide_result = a_extended + b_extended;
                scaled_result = wide_result;
            end

            vote2value_pkg::Q16_SUB: begin
                wide_result = a_extended - b_extended;
                scaled_result = wide_result;
            end

            vote2value_pkg::Q16_MUL: begin
                wide_result = a_extended * b_extended;
                scaled_result = wide_result >>> 16;
            end

            default: begin
                scaled_result = 64'sd0;
            end

        endcase

        // Positive saturation
        if (scaled_result > 64'sd2147483647) begin
            result = 32'sh7FFFFFFF;
            overflow = 1'b1;
        end

        // Negative saturation
        else if (scaled_result < -64'sd2147483648) begin
            result = 32'sh80000000;
            overflow = 1'b1;
        end

        else begin
            result = scaled_result[31:0];
        end

    end

endmodule
