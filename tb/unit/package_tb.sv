module package_tb;

    import vote2value_pkg::*;

    q16_t a;
    q16_t b;
    q16_t zero_value;

    initial begin

        // Test positive conversion
        a = q16_from_int(16'sd2);

        // Test negative conversion
        b = q16_from_int(-16'sd3);

        // Test zero conversion
        zero_value = q16_from_int(16'sd0);

        // Display results
        $display("--------------------------------");
        $display(" VOTE2VALUE PACKAGE TEST");
        $display("--------------------------------");

        $display("Q16 ONE       : %0d", Q16_ONE);
        $display("Q16 ZERO      : %0d", Q16_ZERO);
        $display("2.0 stored    : %0d", a);
        $display("-3.0 stored   : %0d", b);
        $display("0.0 stored    : %0d", zero_value);

        // Assertions
        if (a !== 32'sd131072)
            $fatal(1, "FAIL: Positive conversion");

        if (b !== -32'sd196608)
            $fatal(1, "FAIL: Negative conversion");

        if (zero_value !== Q16_ZERO)
            $fatal(1, "FAIL: Zero conversion");

        if (Q16_ONE !== 32'sd65536)
            $fatal(1, "FAIL: Q16 ONE constant");

        $display("--------------------------------");
        $display("ALL PACKAGE TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
