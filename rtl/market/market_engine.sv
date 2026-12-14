
module market_engine #(
    parameter int NUM_AGENTS = 16
) (
    input vote2value_pkg::q16_t sentiment,
    input vote2value_pkg::q16_t price_momentum,
    input vote2value_pkg::q16_t valuation_gap,

    input vote2value_pkg::strategy_t strategies [NUM_AGENTS],

    output logic [7:0] buy_count,
    output logic [7:0] sell_count,
    output logic [7:0] hold_count,

    output logic signed [8:0] net_demand
);

    import vote2value_pkg::*;

    action_t agent_actions [NUM_AGENTS];

    integer i;

    // Generate independent investor agents
    for (genvar agent = 0; agent < NUM_AGENTS; agent++) begin : GEN_AGENTS

        investor_agent agent_inst (
            .strategy(strategies[agent]),
            .sentiment(sentiment),
            .price_momentum(price_momentum),
            .valuation_gap(valuation_gap),
            .action(agent_actions[agent])
        );

    end

    // Aggregate investor decisions
    always_comb begin

        buy_count = 8'd0;
        sell_count = 8'd0;
        hold_count = 8'd0;
        net_demand = 9'sd0;

        for (i = 0; i < NUM_AGENTS; i = i + 1) begin

            case (agent_actions[i])

                BUY: begin
                    buy_count = buy_count + 1'b1;
                end

                SELL: begin
                    sell_count = sell_count + 1'b1;
                end

                HOLD: begin
                    hold_count = hold_count + 1'b1;
                end

                default: begin
                end

            endcase

        end

        net_demand =
            $signed({1'b0, buy_count}) -
            $signed({1'b0, sell_count});

    end

endmodule
