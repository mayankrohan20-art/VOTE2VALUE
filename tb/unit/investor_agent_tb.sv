
module investor_agent_tb;

    import vote2value_pkg::*;

    strategy_t strategy;
    q16_t sentiment;
    q16_t price_momentum;
    q16_t valuation_gap;

    action_t action;

    investor_agent dut (
        .strategy(strategy),
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .action(action)
    );

    task automatic check_action(
        input action_t expected,
        input string test_name
    );
        #1;

        if (action !== expected)
            $fatal(1, "FAIL: %s | Expected=%0d Actual=%0d",
                   test_name, expected, action);

        $display("PASS: %s", test_name);
    endtask

    initial begin

        sentiment = Q16_ZERO;
        price_momentum = Q16_ZERO;
        valuation_gap = Q16_ZERO;

        // =================================
        // MOMENTUM STRATEGY
        // =================================

        strategy = MOMENTUM;

        sentiment = 32'sd1;
        price_momentum = 32'sd6555;
        check_action(BUY, "Momentum BUY");

        sentiment = -32'sd1;
        price_momentum = -32'sd6555;
        check_action(SELL, "Momentum SELL");

        sentiment = 32'sd1;
        price_momentum = 32'sd6554;
        check_action(HOLD, "Momentum exact threshold");

        sentiment = -32'sd1;
        price_momentum = 32'sd6555;
        check_action(HOLD, "Momentum sentiment mismatch");

        // =================================
        // CONTRARIAN STRATEGY
        // =================================

        strategy = CONTRARIAN;

        sentiment = -32'sd6555;
        check_action(BUY, "Contrarian BUY");

        sentiment = 32'sd6555;
        check_action(SELL, "Contrarian SELL");

        sentiment = -32'sd6554;
        check_action(HOLD, "Contrarian exact threshold");

        // =================================
        // FEAR-DRIVEN STRATEGY
        // =================================

        strategy = FEAR_DRIVEN;

        sentiment = 32'sd32769;
        check_action(BUY, "Fear-driven BUY");

        sentiment = -32'sd32769;
        check_action(SELL, "Fear-driven SELL");

        sentiment = 32'sd32768;
        check_action(HOLD, "Fear-driven exact threshold");

        // =================================
        // FUNDAMENTALS-AWARE STRATEGY
        // =================================

        strategy = FUNDAMENTALS_AWARE;

        valuation_gap = 32'sd6555;
        check_action(BUY, "Fundamentals BUY");

        valuation_gap = -32'sd6555;
        check_action(SELL, "Fundamentals SELL");

        valuation_gap = 32'sd6554;
        check_action(HOLD, "Fundamentals exact threshold");

        // =================================
        // FINAL RESULT
        // =================================

        $display("--------------------------------");
        $display("ALL INVESTOR AGENT TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
