
module valuation_analyzer_tb;

    logic signed [31:0] market_price;
    logic signed [31:0] intrinsic_value;

    logic signed [31:0] premium_discount_pct;
    logic [1:0] valuation_status;
    logic invalid;
    logic overflow;

    localparam logic [1:0] UNDERVALUED = 2'b00;
    localparam logic [1:0] FAIRLY_VALUED = 2'b01;
    localparam logic [1:0] OVERVALUED = 2'b10;

    valuation_analyzer dut (
        .market_price(market_price),
        .intrinsic_value(intrinsic_value),
        .premium_discount_pct(premium_discount_pct),
        .valuation_status(valuation_status),
        .invalid(invalid),
        .overflow(overflow)
    );

    initial begin

        // ==========================================
        // TEST 1: UNDERVALUED
        // Market = 80, Intrinsic = 100
        // ==========================================

        $display("\nTEST 1: Undervalued");

        market_price = 32'sd5242880;
        intrinsic_value = 32'sd6553600;

        #10;

        if (invalid || overflow)
            $fatal(1, "TEST 1 FAILED: Unexpected error");

        if (valuation_status != UNDERVALUED)
            $fatal(1, "TEST 1 FAILED: Incorrect classification");

        if (premium_discount_pct > -32'sd1300000 ||
            premium_discount_pct < -32'sd1320000)
            $fatal(1, "TEST 1 FAILED: Incorrect percentage");

        $display("Premium/discount: %f%%",
                 $itor(premium_discount_pct) / 65536.0);

        $display("PASS: Undervalued");

        // ==========================================
        // TEST 2: FAIRLY VALUED
        // Market = 105, Intrinsic = 100
        // ==========================================

        $display("\nTEST 2: Fairly valued");

        market_price = 32'sd6881280;
        intrinsic_value = 32'sd6553600;

        #10;

        if (invalid || overflow)
            $fatal(1, "TEST 2 FAILED: Unexpected error");

        if (valuation_status != FAIRLY_VALUED)
            $fatal(1, "TEST 2 FAILED: Incorrect classification");

        $display("Premium/discount: %f%%",
                 $itor(premium_discount_pct) / 65536.0);

        $display("PASS: Fairly valued");

        // ==========================================
        // TEST 3: OVERVALUED
        // Market = 125, Intrinsic = 100
        // ==========================================

        $display("\nTEST 3: Overvalued");

        market_price = 32'sd8192000;
        intrinsic_value = 32'sd6553600;

        #10;

        if (invalid || overflow)
            $fatal(1, "TEST 3 FAILED: Unexpected error");

        if (valuation_status != OVERVALUED)
            $fatal(1, "TEST 3 FAILED: Incorrect classification");

        $display("Premium/discount: %f%%",
                 $itor(premium_discount_pct) / 65536.0);

        $display("PASS: Overvalued");

        // ==========================================
        // TEST 4: ZERO INTRINSIC VALUE
        // ==========================================

        $display("\nTEST 4: Zero intrinsic value");

        market_price = 32'sd6553600;
        intrinsic_value = 32'sd0;

        #10;

        if (!invalid)
            $fatal(1, "TEST 4 FAILED: Zero intrinsic value accepted");

        $display("PASS: Zero intrinsic value rejected");

        // ==========================================
        // TEST 5: NEGATIVE MARKET PRICE
        // ==========================================

        $display("\nTEST 5: Negative market price");

        market_price = -32'sd6553600;
        intrinsic_value = 32'sd6553600;

        #10;

        if (!invalid)
            $fatal(1, "TEST 5 FAILED: Negative price accepted");

        $display("PASS: Negative market price rejected");

        // ==========================================
        // FINAL RESULT
        // ==========================================

        $display("\n--------------------------------");
        $display("ALL VALUATION ANALYZER TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

endmodule
