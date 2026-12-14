
module vote2value_top_tb;

    import vote2value_pkg::*;

    logic clk;
    logic rst;
    logic enable;

    q16_t sentiment;
    q16_t price_momentum;
    q16_t valuation_gap;
    strategy_t strategies [16];

    logic start_dcf;
    logic signed [31:0] fcf_1, fcf_2, fcf_3, fcf_4, fcf_5;
    logic signed [31:0] discount_rate;
    logic signed [31:0] growth_rate;

    logic [7:0] buy_count, sell_count, hold_count;
    logic signed [8:0] net_demand;
    logic signed [31:0] market_price;

    logic signed [31:0] intrinsic_value;
    logic dcf_busy, dcf_done, dcf_invalid;

    logic signed [31:0] premium_discount_pct;
    logic [1:0] valuation_status;
    logic valuation_invalid, valuation_overflow;

    logic signed [31:0] price_before_scenario;

    integer cycles;

    localparam logic [1:0] UNDERVALUED = 2'b00;

    vote2value_top dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .strategies(strategies),
        .start_dcf(start_dcf),
        .fcf_1(fcf_1),
        .fcf_2(fcf_2),
        .fcf_3(fcf_3),
        .fcf_4(fcf_4),
        .fcf_5(fcf_5),
        .discount_rate(discount_rate),
        .growth_rate(growth_rate),
        .buy_count(buy_count),
        .sell_count(sell_count),
        .hold_count(hold_count),
        .net_demand(net_demand),
        .market_price(market_price),
        .intrinsic_value(intrinsic_value),
        .dcf_busy(dcf_busy),
        .dcf_done(dcf_done),
        .dcf_invalid(dcf_invalid),
        .premium_discount_pct(premium_discount_pct),
        .valuation_status(valuation_status),
        .valuation_invalid(valuation_invalid),
        .valuation_overflow(valuation_overflow)
    );

    always #5 clk = ~clk;

    initial begin

        // ==========================================
        // INITIALIZATION
        // ==========================================

        clk = 1'b0;
        rst = 1'b1;
        enable = 1'b0;
        start_dcf = 1'b0;

        sentiment = 32'sd65536;
        price_momentum = 32'sd65536;
        valuation_gap = 32'sd0;

        fcf_1 = 32'sd6553600;
        fcf_2 = 32'sd6553600;
        fcf_3 = 32'sd6553600;
        fcf_4 = 32'sd6553600;
        fcf_5 = 32'sd6553600;

        discount_rate = 32'sd6554;
        growth_rate = 32'sd1966;

        cycles = 0;
        price_before_scenario = 32'sd0;

        for (integer i = 0; i < 16; i++)
            strategies[i] = MOMENTUM;

        // ==========================================
        // RESET
        // ==========================================

        repeat (2) @(negedge clk);

        rst = 1'b0;
        enable = 1'b1;

        // ==========================================
        // START DCF
        // ==========================================

        @(negedge clk);
        start_dcf = 1'b1;

        @(negedge clk);
        start_dcf = 1'b0;

        if (!dcf_busy)
            $fatal(1, "FAIL: DCF engine did not enter busy state");

        // ==========================================
        // WAIT FOR DCF COMPLETION
        // ==========================================

        while (!dcf_done && cycles < 100) begin
            @(negedge clk);
            cycles++;
        end

        if (!dcf_done)
            $fatal(1, "FAIL: DCF timeout");

        #1;

        // ==========================================
        // TEST 1: BULLISH MARKET
        // ==========================================

        $display("\n================================");
        $display("TEST 1: BULLISH MARKET");
        $display("================================");

        $display("Buy count: %0d", buy_count);
        $display("Sell count: %0d", sell_count);
        $display("Hold count: %0d", hold_count);
        $display("Net demand: %0d", net_demand);

        $display("Market price: %f",
                 $itor(market_price) / 65536.0);

        $display("Intrinsic value: %f",
                 $itor(intrinsic_value) / 65536.0);

        $display("Premium/discount: %f%%",
                 $itor(premium_discount_pct) / 65536.0);

        if (buy_count != 8'd16)
            $fatal(1, "FAIL: Incorrect bullish buy count");

        if (sell_count != 8'd0 || hold_count != 8'd0)
            $fatal(1, "FAIL: Incorrect bullish distribution");

        if (net_demand != 9'sd16)
            $fatal(1, "FAIL: Incorrect bullish net demand");

        if (dcf_invalid || intrinsic_value <= 32'sd0)
            $fatal(1, "FAIL: DCF calculation invalid");

        if (valuation_invalid || valuation_overflow)
            $fatal(1, "FAIL: Valuation analyzer error");

        if (market_price >= intrinsic_value)
            $fatal(1, "FAIL: Expected market price below intrinsic value");

        if (valuation_status != UNDERVALUED)
            $fatal(1, "FAIL: Expected undervalued classification");

        $display("PASS: Bullish market and DCF valuation");

        // ==========================================
        // TEST 2: BEARISH MARKET
        // ==========================================

        $display("\n================================");
        $display("TEST 2: BEARISH MARKET");
        $display("================================");

        price_before_scenario = market_price;

        @(negedge clk);
        sentiment = -32'sd65536;
        price_momentum = -32'sd65536;

        repeat (2) @(negedge clk);
        #1;

        $display("Buy count: %0d", buy_count);
        $display("Sell count: %0d", sell_count);
        $display("Hold count: %0d", hold_count);
        $display("Net demand: %0d", net_demand);

        $display("Previous price: %f",
                 $itor(price_before_scenario) / 65536.0);

        $display("Current price: %f",
                 $itor(market_price) / 65536.0);

        if (buy_count != 8'd0 ||
            sell_count != 8'd16 ||
            hold_count != 8'd0)
            $fatal(1, "FAIL: Incorrect bearish distribution");

        if (net_demand != -9'sd16)
            $fatal(1, "FAIL: Incorrect bearish net demand");

        if (market_price >= price_before_scenario)
            $fatal(1, "FAIL: Market price did not decrease");

        $display("PASS: Bearish market");

                // ==========================================
        // TEST 3: NEUTRAL MARKET
        // ==========================================

        $display("\n================================");
        $display("TEST 3: NEUTRAL MARKET");
        $display("================================");

        @(negedge clk);
        sentiment = 32'sd0;
        price_momentum = 32'sd0;

        // Allow combinational investor decisions to settle.
        #1;

        if (net_demand != 9'sd0)
            $fatal(1, "FAIL: Neutral inputs did not produce zero demand");

        // Capture price after the next active clock edge.
        @(posedge clk);
        #1;

        price_before_scenario = market_price;

        // Verify no price movement on the following clock.
        @(posedge clk);
        #1;

        $display("Buy count: %0d", buy_count);
        $display("Sell count: %0d", sell_count);
        $display("Hold count: %0d", hold_count);
        $display("Net demand: %0d", net_demand);

        $display("Market price: %f",
                 $itor(market_price) / 65536.0);

        if (buy_count != 8'd0 ||
            sell_count != 8'd0 ||
            hold_count != 8'd16)
            $fatal(1, "FAIL: Incorrect neutral distribution");

        if (net_demand != 9'sd0)
            $fatal(1, "FAIL: Incorrect neutral net demand");

        if (market_price != price_before_scenario)
            $fatal(1, "FAIL: Price changed during neutral market");

        $display("PASS: Neutral market");

        // ==========================================
        // FINAL RESULT
        // ==========================================

        $display("\n================================");
        $display("VOTE2VALUE INTEGRATION RESULTS");
        $display("================================");

        $display("PASS: Bullish scenario");
        $display("PASS: Bearish scenario");
        $display("PASS: Neutral scenario");
        $display("PASS: DCF engine");
        $display("PASS: Valuation analyzer");

        $display("\nALL VOTE2VALUE SYSTEM TESTS PASSED");

        $finish;

    end

endmodule
