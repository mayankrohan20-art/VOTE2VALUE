
module q16_divider_tb;

    logic signed [31:0] numerator;
    logic signed [31:0] denominator;
    logic signed [31:0] quotient;
    logic divide_by_zero;
    logic overflow;

    q16_divider dut (
        .numerator(numerator),
        .denominator(denominator),
        .quotient(quotient),
        .divide_by_zero(divide_by_zero),
        .overflow(overflow)
    );

    initial begin
        // 6.0 / 2.0 = 3.0
        numerator = 32'sd393216;
        denominator = 32'sd131072;
        #1;

        if (quotient !== 32'sd196608)
            $fatal(1, "FAIL: Positive division");
        $display("PASS: Positive division");

        // -6.0 / 2.0 = -3.0
        numerator = -32'sd393216;
        denominator = 32'sd131072;
        #1;

        if (quotient !== -32'sd196608)
            $fatal(1, "FAIL: Negative division");
        $display("PASS: Negative division");

        // 1.0 / 2.0 = 0.5
        numerator = 32'sd65536;
        denominator = 32'sd131072;
        #1;

        if (quotient !== 32'sd32768)
            $fatal(1, "FAIL: Fractional division");
        $display("PASS: Fractional division");

        // Division by zero
        numerator = 32'sd65536;
        denominator = 32'sd0;
        #1;

        if (!divide_by_zero)
            $fatal(1, "FAIL: Divide by zero detection");
        $display("PASS: Divide by zero detection");

        // Saturation
        numerator = 32'sh7FFFFFFF;
        denominator = 32'sd1;
        #1;

        if (!overflow || quotient !== 32'sh7FFFFFFF)
            $fatal(1, "FAIL: Positive saturation");
        $display("PASS: Positive saturation");

        $display("--------------------------------");
        $display("ALL Q16 DIVIDER TESTS PASSED");
        $display("--------------------------------");
        $finish;
    end

endmodule
