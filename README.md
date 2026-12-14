# VOTE2VALUE

## System Architecture

![VOTE2VALUE System Architecture](docs/architecture.svg)

[View Editable Draw.io Diagram](docs/architecture-diagram.drawio)

**A SystemVerilog-based Market Dynamics and Fundamental Valuation Processor**

VOTE2VALUE is an educational hardware-design project that models two perspectives on a stock's value:

- **The voting machine:** A collection of investor agents makes BUY, SELL, or HOLD decisions based on market sentiment, price momentum, and valuation signals.
- **The weighing machine:** A Discounted Cash Flow (DCF) engine estimates intrinsic value using projected free cash flows, a discount rate, and a perpetual growth rate.

The system combines these outputs to compare simulated market price against estimated intrinsic value.

> VOTE2VALUE is a hardware-design and financial-modeling prototype. It is not a real stock predictor, trading system, or investment recommendation.

## Features

- Configurable investor-agent strategies.
- Parallel investor decision processing.
- Market vote aggregation and net-demand calculation.
- Sequential fixed-point market-price updates.
- Q16.16 fixed-point arithmetic.
- Discounted Cash Flow valuation.
- Terminal value calculation.
- Premium/discount analysis.
- Undervalued, fairly valued, and overvalued classification.
- Unit and integration testbenches.
- Verilator-based simulation.

## Architecture

```text
                    VOTE2VALUE TOP
                          |
          +---------------+----------------+
          |                                |
    MARKET SUBSYSTEM                 DCF ENGINE
          |                                |
    +-----+------+                  Projected FCFs
    |            |                  Discount Rate
Investor     Market                      |
Agents       Engine                 Intrinsic Value
    |            |                       |
BUY/SELL/    Net Demand                   |
HOLD             |                       |
                 v                       |
            Price Engine                 |
                 |                       |
            Market Price                 |
                 |                       |
                 +-----------+-----------+
                             |
                     VALUATION ANALYZER
                             |
                  Premium / Discount (%)
                             |
                Undervalued / Fair / Overvalued

## Repository Structure

- `packages/` — shared SystemVerilog types and definitions.
- `rtl/common/` — fixed-point arithmetic modules.
- `rtl/market/` — investor agents, market aggregation, and price engine.
- `rtl/valuation/` — DCF and valuation calculations.
- `rtl/analysis/` — valuation classification.
- `rtl/top/` — subsystem and top-level integration.
- `tb/unit/` — individual module testbenches.
- `tb/integration/` — subsystem and system integration tests.
- `docs/` — design and arithmetic documentation.

## Hardware Modules

| Module | Responsibility |
|---|---|
| investor_agent | Generates BUY, SELL, or HOLD decisions. |
| market_engine | Aggregates investor decisions. |
| price_engine | Updates simulated market price. |
| market_subsystem | Connects market aggregation and price updates. |
| dcf_engine | Calculates intrinsic value. |
| discount_factor_engine | Calculates discount factors independently. |
| terminal_value_calculator | Calculates terminal value independently. |
| dcf_accumulator | Separate DCF accumulation component. |
| valuation_analyzer | Calculates premium/discount and classification. |
| vote2value_top | Integrates the complete system. |

The integrated top-level DCF path uses `dcf_engine`. The other valuation components are separate modules and are not instantiated in the current top-level design.

## Fixed-Point Arithmetic

The design uses signed Q16.16 representation with a scale factor of 65,536.

For example, 100.0 is represented by the raw integer 6,553,600.

See [Arithmetic Documentation](docs/arithmetic.md).

## Requirements

- Verilator 5.x
- C++ compiler
- Make
- macOS or Linux

## Build and Run

Run from the repository root:

    rm -rf obj_dir

    verilator --binary --timing -Wall \
        --top-module vote2value_top_tb \
        packages/vote2value_pkg.sv \
        rtl/common/q16_divider.sv \
        rtl/market/investor_agent.sv \
        rtl/market/market_engine.sv \
        rtl/market/price_engine.sv \
        rtl/top/market_subsystem.sv \
        rtl/valuation/dcf_engine.sv \
        rtl/analysis/valuation_analyzer.sv \
        rtl/top/vote2value_top.sv \
        tb/integration/vote2value_top_tb.sv \
    && ./obj_dir/Vvote2value_top_tb

## Integration Test Results

The top-level integration test passed:

- Bullish market scenario
- Bearish market scenario
- Neutral market scenario
- DCF engine
- Valuation analyzer

ALL VOTE2VALUE SYSTEM TESTS PASSED.

These results demonstrate the tested simulation behavior. They are not formal verification or silicon validation.

## Simulation Results

### Waveform Inspection

The following waveform was generated using Verilator and inspected using Surfer.

![VOTE2VALUE Simulation Waveform](docs/images/vote2value-waveform.png)

### Integration Test Results

| Test | Result |
|---|---|
| Bullish market | PASS |
| Bearish market | PASS |
| Neutral market | PASS |
| DCF valuation engine | PASS |
| Valuation analyzer | PASS |

**Simulation tool:** Verilator 5.054

**Waveform format:** VCD (Value Change Dump)

### Download Simulation Waveform

[View or download the raw VCD waveform](simulations/vote2value_top.vcd).

Open the waveform locally using Surfer:

```bash
surfer simulations/vote2value_top.vcd
``` 


## Simulation Results

### Waveform Inspection

The following waveform was generated using Verilator and inspected using Surfer.

![VOTE2VALUE Simulation Waveform](docs/images/vote2value-waveform.png)

### Integration Test Results

| Test | Result |
|---|---|
| Bullish market | PASS |
| Bearish market | PASS |
| Neutral market | PASS |
| DCF valuation engine | PASS |
| Valuation analyzer | PASS |

**Simulation tool:** Verilator 5.054

**Waveform format:** VCD (Value Change Dump)

### Download Simulation Waveform

[View or download the raw VCD waveform](simulations/vote2value_top.vcd).

Open the waveform locally using Surfer:

```bash
surfer simulations/vote2value_top.vcd
```


## Limitations

- Investor strategies are simplified behavioral models.
- Market price is a toy model driven by net demand.
- DCF results depend on supplied financial assumptions.
- Fixed-point arithmetic has finite precision and range.
- ASIC/FPGA synthesis, physical implementation, and timing closure have not been established.
- This project is educational and is not a production financial system.

## Future Work

- Add configurable agent populations.
- Add assertions and functional coverage.
- Compare alternative aggregation architectures.
- Evaluate synthesis area, timing, and resource utilization.
- Compare sequential and parallel implementations.

## License

License to be determined.
