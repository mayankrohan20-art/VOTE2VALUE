
module market_subsystem #(
    parameter int NUM_AGENTS = 16
) (
    input logic clk,
    input logic rst,
    input logic enable,

    input vote2value_pkg::q16_t sentiment,
    input vote2value_pkg::q16_t price_momentum,
    input vote2value_pkg::q16_t valuation_gap,

    input vote2value_pkg::strategy_t strategies [NUM_AGENTS],

    output logic [7:0] buy_count,
    output logic [7:0] sell_count,
    output logic [7:0] hold_count,
    output logic signed [8:0] net_demand,
    output logic signed [31:0] market_price
);

    market_engine #(
        .NUM_AGENTS(NUM_AGENTS)
    ) market_inst (
        .sentiment(sentiment),
        .price_momentum(price_momentum),
        .valuation_gap(valuation_gap),
        .strategies(strategies),
        .buy_count(buy_count),
        .sell_count(sell_count),
        .hold_count(hold_count),
        .net_demand(net_demand)
    );

    price_engine price_inst (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .net_demand(net_demand),
        .market_price(market_price)
    );

endmodule
