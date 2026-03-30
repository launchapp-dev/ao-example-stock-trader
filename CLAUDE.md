# Stock Trader — AO Example

## What This Project Does

This is an AI-powered market analysis pipeline. Multiple agents debate the merits of each stock
on the watchlist (bull vs bear analysis), a chief strategist issues buy/hold/sell verdicts using
structured reasoning, a risk manager validates proposed trades against hard constraints, and a
portfolio manager generates concrete trade recommendations.

The pipeline runs on a schedule during US market hours (weekdays at 9 AM and 12 PM ET).

## This Is a Simulation

**No real trades are executed. No real money is at risk.**

The `gather-data.sh` script writes realistic-looking simulated market data. The agents analyze
this simulated data exactly as they would analyze real data. To connect live market data, see
the comments in `scripts/gather-data.sh`.

## Directory Structure

```
stock-trader/
├── .ao/workflows/          # AO configuration
│   ├── agents.yaml         # 5 agents: scanner, bull, bear, strategist, risk, portfolio
│   ├── phases.yaml         # 8 phases with routing logic
│   ├── workflows.yaml      # daily-analysis and quick-scan workflows
│   ├── schedules.yaml      # Weekday cron schedules
│   └── mcp-servers.yaml    # filesystem + sequential-thinking
├── config/
│   ├── watchlist.yaml      # Tickers to analyze (AAPL, MSFT, GOOGL, AMZN, JPM, XOM, NVDA)
│   └── risk-params.yaml    # Max position sizes, sector limits, VIX thresholds
├── data/                   # Written by gather-data phase (gitignored except .gitkeep)
├── reports/                # Daily reports (gitignored except .gitkeep)
├── portfolio/
│   └── current-positions.yaml   # Current portfolio state — updated after each rebalance
└── scripts/
    ├── gather-data.sh      # Writes simulated market data to data/
    └── generate-report.sh  # Compiles final markdown report
```

## Key Design Decisions

- **Sequential bull/bear debate**: The bear analyst reads the bull case before writing,
  enabling genuine counter-argument rather than parallel independent analyses
- **Opus only for the final decision**: Expensive model (claude-opus-4-6) reserved for
  the highest-stakes decision. Haiku handles commodity data work.
- **Risk as a hard gate**: The risk manager can block any trade — it's not advisory.
  If risk rejects all trades, the pipeline skips rebalancing entirely.
- **Hold skips rebalancing**: If the strategist issues all-hold verdicts, the pipeline
  jumps directly to report generation. No need to assess risk on zero trades.

## How to Add Real Market Data

Replace `scripts/gather-data.sh` with calls to a real data provider:

```bash
# Option 1: Yahoo Finance (Python, no API key)
pip install yfinance
python3 scripts/fetch-yahoo.py

# Option 2: Alpha Vantage (free: 500 calls/day)
# Get key at: https://www.alphavantage.co/support/#api-key
ALPHA_VANTAGE_KEY=your_key python3 scripts/fetch-alphavantage.py

# Option 3: Polygon.io (generous free tier)
# Get key at: https://polygon.io/
POLYGON_KEY=your_key python3 scripts/fetch-polygon.py
```

## Running the Pipeline

```bash
# Start the daemon (runs on schedule automatically)
ao daemon start

# Run the full analysis manually right now
ao run daily-analysis

# Run just the data gather + scan (no agents spending tokens)
ao run quick-scan
```
