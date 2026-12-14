
module price_engine (
    input logic clk,
    input logic rst,
    input logic enable,
    input logic signed [8:0] net_demand,
    output logic signed [31:0] market_price
);
    import vote2value_pkg::*;

    // Initial market price = 100.0
    localparam q16_t INITIAL_PRICE = 32'sd6553600;

    // Price sensitivity = approximately 0.01
    localparam q16_t PRICE_STEP = 32'sd655;

    logic signed [63:0] demand_extended;
    logic signed [63:0] step_extended;
    logic signed [63:0] price_delta;
    logic signed [63:0] price_extended;
    logic signed [63:0] price_sum;
    logic signed [31:0] next_price;

    always_comb begin
        demand_extended = {{55{net_demand[8]}}, net_demand};
        step_extended = {{32{PRICE_STEP[31]}}, PRICE_STEP};
        price_extended = {{32{market_price[31]}}, market_price};

        price_delta = demand_extended * step_extended;
        price_sum = price_extended + price_delta;

        if (price_sum > 64'sd2147483647)
            next_price = 32'sh7FFFFFFF;
        else if (price_sum < -64'sd2147483648)
            next_price = 32'sh80000000;
        else
            next_price = price_sum[31:0];
    end

    always_ff @(posedge clk) begin
        if (rst)
            market_price <= INITIAL_PRICE;
        else if (enable)
            market_price <= next_price;
    end

endmodule
