
module market_subsystem_tb;

    import vote2value_pkg::*;

    localparam int NUM_AGENTS = 16;
    localparam logic signed [31:0] INITIAL_PRICE = 32'sd6553600;

    logic clk;
    logic rst;
    logic enable;

    q16_t sentiment;
    q16_t price_momentum;
    q16_t valuation_gap;

    strategy_t strategies [NUM_AGENTS];

    logic [7:0] buy_count;
    logic [7:0] sell_count;
    logic [7:0] hold_count;
    logic signed [8:0] net_demand;
    logic signed [31:0] market_price;

    market_subsystem #(
        .NUM_AGENTS(NUM_AGENTS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .strategies(strategies),
        .buy_count(buy_count),
        .sell_count(sell_count),
        .hold_count(hold_count),
        .net_demand(net_demand),
        .market_price(market_price)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic check_price(
        input logic signed [31:0] expected,
        input string test_name
    );
        if (market_price !== expected)
            $fatal(1, "FAIL: %s. Expected %0d, got %0d",
                   test_name, expected, market_price);
        $display("PASS: %s", test_name);
    endtask

    initial begin
        // Four agents per strategy.
        for (int i = 0; i < NUM_AGENTS; i++) begin
            case (i % 4)
                0: strategies[i] = MOMENTUM;
                1: strategies[i] = CONTRARIAN;
                2: strategies[i] = FEAR_DRIVEN;
                3: strategies[i] = FUNDAMENTALS_AWARE;
                default: strategies[i] = MOMENTUM;
            endcase
        end

        rst = 1'b1;
        enable = 1'b0;
        sentiment = Q16_ZERO;
        price_momentum = Q16_ZERO;
        valuation_gap = Q16_ZERO;

        @(posedge clk);
        #1;
        check_price(INITIAL_PRICE, "Initial market price");

        rst = 1'b0;
        enable = 1'b1;

        // Bullish market conditions.
        sentiment = q16_from_int(16'sd1);
        price_momentum = 32'sd13107;
        valuation_gap = 32'sd13107;

        #1;
        if (buy_count != 8'd12 ||
            sell_count != 8'd4 ||
            hold_count != 8'd0 ||
            net_demand != 9'sd8)
            $fatal(1, "FAIL: Bullish investor aggregation");

        $display("PASS: Bullish investor aggregation");

        @(posedge clk);
        #1;
        check_price(INITIAL_PRICE + 32'sd5240,
                    "Bullish price update");

        // Neutral conditions: price should remain unchanged.
        sentiment = Q16_ZERO;
        price_momentum = Q16_ZERO;
        valuation_gap = Q16_ZERO;

        #1;
        if (net_demand != 9'sd0)
            $fatal(1, "FAIL: Neutral net demand");

        @(posedge clk);
        #1;
        check_price(INITIAL_PRICE + 32'sd5240,
                    "Neutral price stability");

        // Bearish market conditions.
        sentiment = -32'sd65536;
        price_momentum = -32'sd13107;
        valuation_gap = -32'sd13107;

        #1;
        if (buy_count != 8'd4 ||
            sell_count != 8'd12 ||
            hold_count != 8'd0 ||
            net_demand != -9'sd8)
            $fatal(1, "FAIL: Bearish investor aggregation");

        $display("PASS: Bearish investor aggregation");

        @(posedge clk);
        #1;
        check_price(INITIAL_PRICE,
                    "Bearish price reversal");

        $display("--------------------------------");
        $display("ALL MARKET SUBSYSTEM TESTS PASSED");
        $display("--------------------------------");
        $finish;
    end

endmodule
