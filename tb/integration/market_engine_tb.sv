
module market_engine_tb;

    import vote2value_pkg::*;

    localparam int NUM_AGENTS = 16;

    q16_t sentiment;
    q16_t price_momentum;
    q16_t valuation_gap;

    strategy_t strategies [NUM_AGENTS];

    logic [7:0] buy_count;
    logic [7:0] sell_count;
    logic [7:0] hold_count;

    logic signed [8:0] net_demand;

    market_engine #(
        .NUM_AGENTS(NUM_AGENTS)
    ) dut (
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .strategies(strategies),
        .buy_count(buy_count),
        .sell_count(sell_count),
        .hold_count(hold_count),
        .net_demand(net_demand)
    );

    integer i;

    initial begin

        // Assign four investors to each strategy
        for (i = 0; i < NUM_AGENTS; i = i + 1) begin
            case (i % 4)
                0: strategies[i] = MOMENTUM;
                1: strategies[i] = CONTRARIAN;
                2: strategies[i] = FEAR_DRIVEN;
                3: strategies[i] = FUNDAMENTALS_AWARE;
            endcase
        end

        // =====================================
        // TEST 1: BULLISH MARKET
        // =====================================

        sentiment      = 32'sd65536;
        price_momentum = 32'sd13107;
        valuation_gap  = 32'sd13107;

        #1;

        if (buy_count !== 8'd12 ||
            sell_count !== 8'd4 ||
            hold_count !== 8'd0 ||
            net_demand !== 9'sd8)
            $fatal(1, "FAIL: Bullish market");

        $display("PASS: Bullish market");
        $display("BUY=%0d SELL=%0d HOLD=%0d NET=%0d",
                 buy_count, sell_count, hold_count, net_demand);

        // =====================================
        // TEST 2: NEUTRAL MARKET
        // =====================================

        sentiment      = Q16_ZERO;
        price_momentum = Q16_ZERO;
        valuation_gap  = Q16_ZERO;

        #1;

        if (buy_count !== 8'd0 ||
            sell_count !== 8'd0 ||
            hold_count !== 8'd16 ||
            net_demand !== 9'sd0)
            $fatal(1, "FAIL: Neutral market");

        $display("PASS: Neutral market");
        $display("BUY=%0d SELL=%0d HOLD=%0d NET=%0d",
                 buy_count, sell_count, hold_count, net_demand);

        // =====================================
        // TEST 3: BEARISH MARKET
        // =====================================

        sentiment      = -32'sd65536;
        price_momentum = -32'sd13107;
        valuation_gap  = -32'sd13107;

        #1;

        if (buy_count !== 8'd4 ||
            sell_count !== 8'd12 ||
            hold_count !== 8'd0 ||
            net_demand !== -9'sd8)
            $fatal(1, "FAIL: Bearish market");

        $display("PASS: Bearish market");
        $display("BUY=%0d SELL=%0d HOLD=%0d NET=%0d",
                 buy_count, sell_count, hold_count, net_demand);

        // =====================================
        // FINAL RESULT
        // =====================================

        $display("--------------------------------");
        $display("ALL MARKET ENGINE TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
