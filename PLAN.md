# Stock Trader — Example Plan

## Overview

A market analysis pipeline that gathers financial data, runs independent bull and bear analyses, synthesizes a trading signal via structured debate, assesses risk, and outputs portfolio rebalancing recommendations. Runs on a schedule aligned to US market hours.

This example showcases AO as a **decision-making system** — multiple agents argue opposing positions, a decision contract forces a structured verdict, and scheduled workflows keep the pipeline running autonomously during trading hours.

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **market-scanner** | `claude-haiku-4-5` | Fast data gatherer — pulls market data, news headlines, sector performance |
| **bull-analyst** | `claude-sonnet-4-6` | Optimistic analyst — finds reasons to buy, identifies upside catalysts |
| **bear-analyst** | `claude-sonnet-4-6` | Pessimistic analyst — finds reasons to sell, identifies downside risks |
| **chief-strategist** | `claude-opus-4-6` | Senior decision-maker — weighs bull/bear arguments, issues buy/hold/sell verdict |
| **risk-manager** | `claude-haiku-4-5` | Risk assessor — checks position sizing, portfolio concentration, volatility |
| **portfolio-manager** | `claude-sonnet-4-6` | Executes rebalancing — generates trade orders based on strategy + risk constraints |

**Models used:** 3 different models (Haiku, Sonnet, Opus) — fast agents for data work, Sonnet for analysis, Opus for final decisions.

---

## Phase Pipeline

```
1. gather-data         (command)   — Fetch market data, write to data/
2. scan-market         (agent)     — market-scanner reads data, produces market summary
3. bull-analysis       (agent)     — bull-analyst argues the buy case
4. bear-analysis       (agent)     — bear-analyst argues the sell case
5. strategy-decision   (agent)     — chief-strategist weighs both sides, issues verdict
                                      Decision contract: { verdict: buy|hold|sell, conviction: 1-10, reasoning }
   on_verdict:
     buy  → assess-risk
     sell → assess-risk
     hold → generate-report (skip risk/rebalance, just report)
6. assess-risk         (agent)     — risk-manager checks constraints
                                      Decision contract: { verdict: approve|reduce|reject, max_position_pct, reasoning }
   on_verdict:
     approve → rebalance-portfolio
     reduce  → rebalance-portfolio (with reduced sizing)
     reject  → generate-report (position too risky, report only)
7. rebalance-portfolio (agent)     — portfolio-manager generates trade recommendations
8. generate-report     (command)   — Compile all outputs into daily report
```

### Key Routing

- **Bull/Bear run in sequence** (bear reads bull's case to counter-argue — creates real debate)
- **Strategy decision** uses a decision contract with 3 verdicts: buy, hold, sell
- **Risk assessment** gates the trade — can approve, reduce size, or reject entirely
- **Hold verdict** skips directly to report generation (no trade needed)
- **Reject verdict** from risk also skips to report (too risky)

---

## Workflows

### `daily-analysis` (default)
Full pipeline: gather → scan → bull → bear → decide → risk → rebalance → report

### Rework loops
- If strategy-decision can't reach conviction > 3, verdict = hold (no rework, just skip to report)
- If risk-manager rejects, skip to report with explanation

---

## Schedule

```yaml
market-morning:
  cron: "0 9 * * 1-5"    # 9 AM ET, weekdays only
  workflow_ref: daily-analysis
  description: "Pre-market analysis run"

market-midday:
  cron: "0 12 * * 1-5"   # 12 PM ET, weekdays
  workflow_ref: daily-analysis
  description: "Midday reassessment"
```

---

## MCP Servers

- **filesystem** — read/write market data files, reports, portfolio state
- **sequential-thinking** — used by chief-strategist for structured reasoning through bull/bear arguments

---

## Supporting Files

```
examples/stock-trader/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   ├── schedules.yaml
│   └── mcp-servers.yaml
├── config/
│   ├── watchlist.yaml          # Tickers to analyze (AAPL, MSFT, GOOGL, etc.)
│   └── risk-params.yaml        # Max position size, sector limits, volatility thresholds
├── data/                       # Market data written by gather-data command
├── reports/                    # Generated daily reports
├── portfolio/
│   └── current-positions.yaml  # Current portfolio state
├── PLAN.md
├── CLAUDE.md
└── README.md
```

---

## AO Features Demonstrated

1. **Scheduled workflows** — cron-based runs during market hours (weekdays only)
2. **Command phases** — shell script to fetch/simulate market data
3. **Decision contracts** — structured buy/hold/sell verdicts with conviction scores
4. **Multi-agent debate** — bull vs bear analysts argue opposing positions
5. **Verdict-based routing** — different paths for buy, hold, sell; approve, reduce, reject
6. **Multi-model routing** — Haiku for fast tasks, Sonnet for analysis, Opus for decisions
7. **MCP servers** — filesystem for data persistence, sequential-thinking for strategy

---

## README Outline

1. One-liner: "AI-powered stock analysis pipeline with bull/bear debate and automated trading signals"
2. Workflow diagram (ASCII showing the phase flow with decision branches)
3. Quick start: `cd examples/stock-trader && ao daemon start`
4. Agent roster table
5. How the debate works (bull → bear → strategist)
6. Decision contracts explained
7. Configuration (watchlist, risk params)
8. AO features demonstrated
9. Requirements (no API keys needed — uses simulated data for demo)

---

## Design Decisions

- **No real trading APIs** — this is a demo. The gather-data command writes simulated market data so the example runs without API keys. The README notes where you'd plug in Alpha Vantage, Yahoo Finance, etc.
- **Sequential bull/bear** — bear reads bull's output to create genuine counter-arguments, not parallel independent analyses.
- **Opus for strategy only** — expensive model reserved for the highest-value decision. Haiku handles commodity work.
- **Risk as a gate, not advisory** — risk-manager can block trades entirely, demonstrating hard gates in AO.
