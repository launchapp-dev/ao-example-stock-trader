# Stock Trader — AI Market Analysis Pipeline

AI-powered stock analysis pipeline with bull/bear agent debate, structured decision contracts, risk management gates, and automated trading signals — running on a weekday schedule.

## How It Works

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         DAILY ANALYSIS WORKFLOW                             │
└─────────────────────────────────────────────────────────────────────────────┘

  [gather-data]           Shell script writes simulated market data to data/
       │
       ▼
  [scan-market]           market-scanner (Haiku) reads data, produces market summary
       │
       ▼
  [bull-analysis]         bull-analyst (Sonnet) builds the buy case for each ticker
       │
       ▼
  [bear-analysis]         bear-analyst (Sonnet) reads bull case, constructs rebuttal
       │
       ▼
  [strategy-decision]     chief-strategist (Opus) weighs both sides, issues verdicts
       │
       ├── verdict: hold ──────────────────────────────────────┐
       │                                                        │
       └── verdict: trade                                       │
               │                                               │
               ▼                                               │
         [assess-risk]    risk-manager (Haiku) checks limits   │
               │                                               │
               ├── verdict: reject-all ────────────────────────┤
               │                                               │
               └── verdict: proceed                            │
                       │                                       │
                       ▼                                       │
               [rebalance-portfolio]  portfolio-manager writes │
               trade recommendations & updates positions        │
                       │                                       │
                       ▼                                       ▼
                  [generate-report]  ◄──────────────────────────
                       │
                       ▼
              reports/report-YYYY-MM-DD.md
```

**Key routing:**
- If strategist verdict = **hold** → skip risk + rebalance, go straight to report
- If risk rejects all trades → skip rebalance, go straight to report
- Bull and bear run **sequentially** — bear reads bull's case to enable genuine debate

## Quick Start

```bash
cd examples/stock-trader

# Start the daemon (runs on schedule: 9 AM and 12 PM ET, weekdays)
ao daemon start

# Run the full pipeline immediately
ao run daily-analysis

# Run a lightweight scan (no debate, no trades — just data + summary)
ao run quick-scan
```

## Agents

| Agent | Model | Role |
|-------|-------|------|
| **market-scanner** | `claude-haiku-4-5` | Reads raw data, produces structured market summary |
| **bull-analyst** | `claude-sonnet-4-6` | Constructs the strongest buy case for each ticker |
| **bear-analyst** | `claude-sonnet-4-6` | Reads bull case and constructs point-by-point rebuttal |
| **chief-strategist** | `claude-opus-4-6` | Weighs the debate, issues buy/hold/sell verdicts |
| **risk-manager** | `claude-haiku-4-5` | Validates trades against hard portfolio limits |
| **portfolio-manager** | `claude-sonnet-4-6` | Generates concrete trade recommendations |

## AO Features Demonstrated

| Feature | Where Used |
|---------|-----------|
| **Scheduled workflows** | `schedules.yaml` — runs at 9 AM and 12 PM ET on weekdays |
| **Command phases** | `gather-data` (shell script) and `generate-report` (shell script) |
| **Decision contracts** | `strategy-decision` (buy/hold/sell) and `assess-risk` (approve/reduce/reject) |
| **Verdict routing** | Hold → skip to report; reject-all → skip rebalance |
| **Multi-agent debate** | Bull analyst → bear analyst → chief strategist adjudicates |
| **Multi-model routing** | Haiku for fast tasks, Sonnet for analysis, Opus for final decisions |
| **MCP: filesystem** | All agents read/write data and reports via filesystem MCP |
| **MCP: sequential-thinking** | Chief strategist uses structured reasoning to weigh arguments |

## Configuration

### Watchlist (`config/watchlist.yaml`)
Edit to change which tickers are analyzed. Default: AAPL, MSFT, GOOGL, AMZN, JPM, XOM, NVDA.

### Risk Parameters (`config/risk-params.yaml`)
Hard limits enforced by the risk manager:
- Max 8% position size per stock (5% for new positions)
- Max 30% sector concentration
- Beta limits tighten when VIX > 25
- Portfolio-level 10% drawdown halt

### Portfolio State (`portfolio/current-positions.yaml`)
Current holdings — updated automatically after each rebalancing run.

## The Bull/Bear Debate

The debate is designed to generate real intellectual conflict:

1. **Bull analyst** reviews market data and makes the strongest possible case for each ticker — citing specific price levels, catalysts, and risk/reward setups. Conviction score 1-10.

2. **Bear analyst** reads the bull's full report before writing. It directly quotes and rebuts each bull argument, then adds independent bearish evidence. This creates a genuine back-and-forth, not parallel independent analyses.

3. **Chief strategist** reads both reports and uses the `sequential-thinking` MCP server to reason step-by-step through each argument before issuing a verdict.

If the strategist's average conviction is below 4, all verdicts default to **hold** — the pipeline skips trading entirely and generates a report explaining why.

## Requirements

**No API keys needed** — the `gather-data.sh` script writes realistic simulated market data.

To connect live data, see `CLAUDE.md` for integration options (Yahoo Finance, Alpha Vantage, Polygon.io).

**MCP servers required:**
```bash
npm install -g @modelcontextprotocol/server-filesystem
npm install -g @modelcontextprotocol/server-sequential-thinking
```

**Optional for report generation:**
```bash
pip install pyyaml  # for portfolio summary in reports
```

## Output

Each run produces:
- `data/market-summary.md` — scanner's market overview
- `data/bull-case.md` — bull analyst's report
- `data/bear-case.md` — bear analyst's rebuttal
- `data/strategy-verdicts.json` — structured buy/hold/sell decisions
- `data/risk-verdicts.json` — risk approval/rejection per trade
- `reports/trades-YYYY-MM-DD.yaml` — trade recommendations (if any)
- `reports/report-YYYY-MM-DD.md` — compiled daily report
