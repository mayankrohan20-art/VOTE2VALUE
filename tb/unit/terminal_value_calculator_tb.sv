
module terminal_value_calculator_tb;

    logic signed [31:0] final_fcf;
    logic signed [31:0] growth_rate;
    logic signed [31:0] discount_rate;

    logic signed [31:0] terminal_value;
    logic invalid;
    logic overflow;

    terminal_value_calculator dut (
        .final_fcf(final_fcf),
        .growth_rate(growth_rate),
        .discount_rate(discount_rate),
        .terminal_value(terminal_value),
        .invalid(invalid),
        .overflow(overflow)
    );

    initial begin

        // Test 1: Valid terminal value.
        final_fcf = 32'sd6553600;  // 100.0
        growth_rate = 32'sd1966;   // Approximately 3%
        discount_rate = 32'sd6554; // Approximately 10%

        #10;

        $display("--------------------------------");
        $display("TERMINAL VALUE CALCULATOR");
        $display("--------------------------------");

        $display("FCF: 100.0");
        $display("Growth rate: approximately 3%%");
        $display("Discount rate: approximately 10%%");

        $display("Raw terminal value: %0d", terminal_value);

        $display(
            "Terminal value: %f",
            $itor(terminal_value) / 65536.0
        );

        if (invalid)
            $fatal(1, "FAIL: Valid input marked invalid");

        if (overflow)
            $fatal(1, "FAIL: Unexpected overflow");

        if (
            terminal_value < 32'sd96300000 ||
            terminal_value > 32'sd96500000
        )
            $fatal(1, "FAIL: Incorrect terminal value");

        $display("PASS: Valid terminal value");

        // Test 2: Invalid discount/growth relationship.
        discount_rate = 32'sd1311; // Approximately 2%.
        growth_rate = 32'sd1966;   // Approximately 3%.

        #10;

        if (!invalid)
            $fatal(1, "FAIL: Invalid rates were accepted");

        $display("PASS: Invalid rate relationship detected");

        $display("--------------------------------");
        $display("ALL TERMINAL VALUE TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
