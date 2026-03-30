#!/usr/bin/env bash
# gather-data.sh — Generates simulated market data for the stock-trader demo
#
# In a real deployment, replace this script with calls to your data provider:
#   - Alpha Vantage: https://www.alphavantage.co/ (free tier: 500 calls/day)
#   - Yahoo Finance (yfinance): pip install yfinance && python fetch.py
#   - Polygon.io: https://polygon.io/ (generous free tier)
#   - Quandl/Nasdaq Data Link for fundamentals
#
# This script writes realistic-looking simulated data so the example runs
# without any API keys or external dependencies.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../data"
mkdir -p "$DATA_DIR"

DATE=$(date +%Y-%m-%d)
echo "Gathering market data for $DATE..."

# ─── Market Snapshot (prices, volumes, news) ──────────────────────────────────
cat > "$DATA_DIR/market-snapshot.json" << 'EOF'
{
  "date": "2026-03-30",
  "market_open": true,
  "tickers": {
    "AAPL": {
      "name": "Apple Inc.",
      "prev_close": 178.25,
      "open": 179.10,
      "high": 181.45,
      "low": 178.60,
      "last": 180.92,
      "change": 2.67,
      "change_pct": 1.50,
      "volume": 58420000,
      "avg_volume_30d": 55000000,
      "volume_ratio": 1.06,
      "beta": 1.20,
      "market_cap_b": 2780,
      "pe_ratio": 28.5,
      "52w_high": 199.62,
      "52w_low": 164.08,
      "headlines": [
        "Apple Intelligence features drive record iPhone upgrade cycle, analysts say",
        "EU antitrust probe into App Store commissions expands to new markets",
        "Apple Vision Pro sales improving in Q2, supply constraints easing"
      ]
    },
    "MSFT": {
      "name": "Microsoft Corporation",
      "prev_close": 412.80,
      "open": 415.20,
      "high": 418.90,
      "low": 413.05,
      "last": 417.35,
      "change": 4.55,
      "change_pct": 1.10,
      "volume": 21340000,
      "avg_volume_30d": 22000000,
      "volume_ratio": 0.97,
      "beta": 0.90,
      "market_cap_b": 3100,
      "pe_ratio": 34.2,
      "52w_high": 430.82,
      "52w_low": 362.90,
      "headlines": [
        "Azure AI revenue grows 35% YoY, beats analyst estimates by $800M",
        "Microsoft Copilot enterprise adoption reaches 500,000 paying customers",
        "Activision integration complete, gaming revenue up 61% in latest quarter"
      ]
    },
    "GOOGL": {
      "name": "Alphabet Inc.",
      "prev_close": 168.40,
      "open": 167.80,
      "high": 170.15,
      "low": 166.90,
      "last": 168.05,
      "change": -0.35,
      "change_pct": -0.21,
      "volume": 24180000,
      "avg_volume_30d": 26000000,
      "volume_ratio": 0.93,
      "beta": 1.05,
      "market_cap_b": 2090,
      "pe_ratio": 22.8,
      "52w_high": 191.75,
      "52w_low": 130.67,
      "headlines": [
        "DOJ antitrust trial enters closing arguments — search monopoly decision expected Q3",
        "Gemini 2.0 Pro outperforms GPT-4o on coding and math benchmarks",
        "YouTube Premium subscriber growth slows as streaming market matures"
      ]
    },
    "AMZN": {
      "name": "Amazon.com Inc.",
      "prev_close": 192.60,
      "open": 194.20,
      "high": 196.80,
      "low": 193.10,
      "last": 195.45,
      "change": 2.85,
      "change_pct": 1.48,
      "volume": 36750000,
      "avg_volume_30d": 34000000,
      "volume_ratio": 1.08,
      "beta": 1.30,
      "market_cap_b": 2050,
      "pe_ratio": 42.1,
      "52w_high": 201.20,
      "52w_low": 151.61,
      "headlines": [
        "AWS announces Project Rainforest: 50 new AI inference data centers by 2027",
        "Amazon grocery delivery market share hits 18%, surpassing Instacart",
        "Prime membership reaches 230M globally, ad revenue up 19% QoQ"
      ]
    },
    "JPM": {
      "name": "JPMorgan Chase & Co.",
      "prev_close": 201.15,
      "open": 200.40,
      "high": 202.80,
      "low": 199.50,
      "last": 200.70,
      "change": -0.45,
      "change_pct": -0.22,
      "volume": 11230000,
      "avg_volume_30d": 12500000,
      "volume_ratio": 0.90,
      "beta": 1.15,
      "market_cap_b": 575,
      "pe_ratio": 11.8,
      "52w_high": 220.45,
      "52w_low": 183.20,
      "headlines": [
        "Jamie Dimon warns of 'serious' recession risk if tariffs persist beyond Q3",
        "JPM net interest income guidance lowered 3% on expected rate cuts",
        "Investment banking fees surge 42% as M&A activity rebounds"
      ]
    },
    "XOM": {
      "name": "Exxon Mobil Corporation",
      "prev_close": 110.90,
      "open": 109.80,
      "high": 111.20,
      "low": 109.10,
      "last": 109.65,
      "change": -1.25,
      "change_pct": -1.13,
      "volume": 18940000,
      "avg_volume_30d": 20000000,
      "volume_ratio": 0.95,
      "beta": 0.85,
      "market_cap_b": 468,
      "pe_ratio": 14.2,
      "52w_high": 126.34,
      "52w_low": 101.26,
      "headlines": [
        "WTI crude falls 2.1% on surprise inventory build and OPEC+ production increase signal",
        "Exxon Pioneer integration delivers $500M in synergies ahead of schedule",
        "Natural gas production guidance raised 8% on Permian Basin outperformance"
      ]
    },
    "NVDA": {
      "name": "NVIDIA Corporation",
      "prev_close": 875.40,
      "open": 882.00,
      "high": 895.60,
      "low": 878.20,
      "last": 888.75,
      "change": 13.35,
      "change_pct": 1.53,
      "volume": 42680000,
      "avg_volume_30d": 45000000,
      "volume_ratio": 0.95,
      "beta": 1.75,
      "market_cap_b": 2180,
      "pe_ratio": 68.4,
      "52w_high": 974.00,
      "52w_low": 505.48,
      "headlines": [
        "Blackwell GPU shipments accelerate — hyperscaler capex expected at record $280B in 2026",
        "NVDA China sales restrictions tighten further under BIS rule update",
        "Microsoft, Google extend NVDA GPU contracts worth $45B through 2028"
      ]
    }
  }
}
EOF

# ─── Sector Performance ────────────────────────────────────────────────────────
cat > "$DATA_DIR/sector-performance.json" << 'EOF'
{
  "date": "2026-03-30",
  "sectors": {
    "Technology": { "etf": "XLK", "change_pct": 1.35, "ytd_pct": 8.2 },
    "Communication Services": { "etf": "XLC", "change_pct": 0.28, "ytd_pct": 3.1 },
    "Consumer Discretionary": { "etf": "XLY", "change_pct": 0.95, "ytd_pct": 5.8 },
    "Financials": { "etf": "XLF", "change_pct": -0.18, "ytd_pct": 4.2 },
    "Energy": { "etf": "XLE", "change_pct": -1.05, "ytd_pct": -2.4 },
    "Healthcare": { "etf": "XLV", "change_pct": 0.42, "ytd_pct": 1.9 },
    "Industrials": { "etf": "XLI", "change_pct": 0.61, "ytd_pct": 3.7 },
    "Materials": { "etf": "XLB", "change_pct": -0.33, "ytd_pct": -0.8 },
    "Real Estate": { "etf": "XLRE", "change_pct": -0.55, "ytd_pct": -3.2 },
    "Utilities": { "etf": "XLU", "change_pct": -0.22, "ytd_pct": -1.1 },
    "Consumer Staples": { "etf": "XLP", "change_pct": 0.15, "ytd_pct": 2.1 }
  }
}
EOF

# ─── Market Breadth ────────────────────────────────────────────────────────────
cat > "$DATA_DIR/market-breadth.json" << 'EOF'
{
  "date": "2026-03-30",
  "sp500": {
    "last": 5284.50,
    "change_pct": 0.72,
    "advancers": 312,
    "decliners": 188,
    "advance_decline_ratio": 1.66,
    "new_52w_highs": 42,
    "new_52w_lows": 8
  },
  "vix": {
    "last": 18.4,
    "prev_close": 19.2,
    "change": -0.8,
    "interpretation": "moderate — markets cautious but not panicking"
  },
  "fear_greed_index": 52,
  "fear_greed_label": "Neutral",
  "put_call_ratio": 0.88,
  "margin_debt_change_mom_pct": -2.1,
  "macro_events_today": [
    "8:30 AM: PCE Inflation (Feb) — Actual: 2.5%, Expected: 2.6% (slight beat)",
    "10:00 AM: U. Michigan Consumer Sentiment — Actual: 79.4, Expected: 81.0 (miss)",
    "No Fed speakers scheduled today"
  ]
}
EOF

echo "Market data written to $DATA_DIR/"
echo "  - market-snapshot.json (price data + news for 7 tickers)"
echo "  - sector-performance.json (11 sector ETFs)"
echo "  - market-breadth.json (VIX, breadth indicators, macro events)"
echo ""
echo "Note: This is simulated data. For live data, integrate:"
echo "  - Alpha Vantage (free): https://www.alphavantage.co/"
echo "  - Yahoo Finance (Python): pip install yfinance"
echo "  - Polygon.io: https://polygon.io/"
