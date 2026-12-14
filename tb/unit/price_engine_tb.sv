
module price_engine_tb;

    logic clk;
    logic rst;
    logic enable;

    logic signed [8:0] net_demand;
    logic signed [31:0] market_price;

    localparam logic signed [31:0] INITIAL_PRICE =
        32'sd6553600;

  

    price_engine dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .net_demand(net_demand),
        .market_price(market_price)
    );

    // 10 ns clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        rst = 1'b1;
        enable = 1'b0;
        net_demand = 9'sd0;

        // Reset
        @(posedge clk);
        #1;

        if (market_price !== INITIAL_PRICE)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Synchronous reset");

        // Positive demand
        rst = 1'b0;
        enable = 1'b1;
        net_demand = 9'sd8;

        @(posedge clk);
        #1;

        if (market_price !== INITIAL_PRICE + 32'sd5240)
            $fatal(1, "FAIL: Positive demand");

        $display("PASS: Positive demand");

        // Another positive demand
        @(posedge clk);
        #1;

        if (market_price !== INITIAL_PRICE + 32'sd10480)
            $fatal(1, "FAIL: Accumulated demand");

        $display("PASS: Accumulated demand");

        // Negative demand
        net_demand = -9'sd8;

        @(posedge clk);
        #1;

        if (market_price !== INITIAL_PRICE + 32'sd5240)
            $fatal(1, "FAIL: Negative demand");

        $display("PASS: Negative demand");

        // Disable price updates
        enable = 1'b0;

        @(posedge clk);
        #1;

        if (market_price !== INITIAL_PRICE + 32'sd5240)
            $fatal(1, "FAIL: Enable control");

        $display("PASS: Enable control");

        $display("--------------------------------");
        $display("ALL PRICE ENGINE TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
