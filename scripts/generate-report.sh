#!/usr/bin/env bash
# generate-report.sh — Compiles all analysis outputs into a daily markdown report
# Called as the final phase of the daily-analysis workflow.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR/.."
REPORTS_DIR="$ROOT_DIR/reports"
DATA_DIR="$ROOT_DIR/data"

mkdir -p "$REPORTS_DIR"

DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M)
REPORT_FILE="$REPORTS_DIR/report-$DATE.md"

echo "Generating daily report: $REPORT_FILE"

cat > "$REPORT_FILE" << REPORT_EOF
# Stock Analysis Report — $DATE

*Generated at $TIME ET by the AO stock-trader pipeline*

---

## Market Overview

$(cat "$DATA_DIR/market-breadth.json" 2>/dev/null | python3 -c "
import json, sys
d = json.load(sys.stdin)
sp = d['sp500']
vix = d['vix']
print(f\"**S&P 500:** {sp['last']:,.2f} ({sp['change_pct']:+.2f}%)\")
print(f\"**Breadth:** {sp['advancers']} advancing / {sp['decliners']} declining (A/D ratio: {sp['advance_decline_ratio']:.2f})\")
print(f\"**New Highs/Lows:** {sp['new_52w_highs']} / {sp['new_52w_lows']}\")
print(f\"**VIX:** {vix['last']} ({vix['change']:+.1f}) — {vix['interpretation']}\")
print(f\"**Fear/Greed:** {d['fear_greed_index']} — {d['fear_greed_label']}\")
" 2>/dev/null || echo "*Market breadth data unavailable*")

### Macro Events
$(cat "$DATA_DIR/market-breadth.json" 2>/dev/null | python3 -c "
import json, sys
d = json.load(sys.stdin)
for e in d.get('macro_events_today', []):
    print(f'- {e}')
" 2>/dev/null || echo "*No macro data*")

---

## Market Summary

$(cat "$DATA_DIR/market-summary.md" 2>/dev/null || echo "*Market summary not generated (scan-market phase may have been skipped)*")

---

## Bull Case

$(cat "$DATA_DIR/bull-case.md" 2>/dev/null || echo "*Bull analysis not generated*")

---

## Bear Case

$(cat "$DATA_DIR/bear-case.md" 2>/dev/null || echo "*Bear analysis not generated*")

---

## Strategy Verdicts

$(python3 -c "
import json, sys
try:
    with open('$DATA_DIR/strategy-verdicts.json') as f:
        verdicts = json.load(f)
    print('| Ticker | Verdict | Conviction | Price Target | Time Horizon |')
    print('|--------|---------|------------|--------------|--------------|')
    for v in verdicts:
        verdict_emoji = {'buy': 'BUY', 'sell': 'SELL', 'hold': 'HOLD'}.get(v['verdict'], v['verdict'].upper())
        print(f\"| {v['ticker']} | **{verdict_emoji}** | {v['conviction']}/10 | {v.get('price_target', 'N/A')} | {v.get('time_horizon', 'N/A')} |\")
    print()
    for v in verdicts:
        print(f\"**{v['ticker']}:** {v['reasoning']}\")
        print()
except:
    print('*Strategy verdicts not generated (all hold)*')
" 2>/dev/null)

---

## Risk Assessment

$(python3 -c "
import json
try:
    with open('$DATA_DIR/risk-verdicts.json') as f:
        verdicts = json.load(f)
    print('| Ticker | Risk Verdict | Max Position % | Reasoning |')
    print('|--------|-------------|----------------|-----------|')
    for v in verdicts:
        print(f\"| {v['ticker']} | {v['verdict'].upper()} | {v['max_position_pct']*100:.1f}% | {v['reasoning']} |\")
except:
    print('*Risk assessment not required (no actionable signals)*')
" 2>/dev/null)

---

## Trade Recommendations

$(ls "$REPORTS_DIR/trades-$DATE.yaml" 2>/dev/null && cat "$REPORTS_DIR/trades-$DATE.yaml" || echo "*No trades executed today*")

---

## Portfolio Summary

$(python3 -c "
import yaml
try:
    with open('$ROOT_DIR/portfolio/current-positions.yaml') as f:
        p = yaml.safe_load(f)
    print(f\"**Portfolio Value:** \${p['portfolio_value_usd']:,.2f}\")
    print(f\"**Cash:** \${p['cash_usd']:,.2f} ({p['cash_usd']/p['portfolio_value_usd']*100:.1f}%)\")
    print(f\"**Invested:** \${p['invested_usd']:,.2f} ({p['invested_usd']/p['portfolio_value_usd']*100:.1f}%)\")
    print(f\"**Drawdown from Peak:** {p.get('current_drawdown_pct', 0)*100:.2f}%\")
    print()
    print('| Ticker | Shares | Market Value | P&L | P&L % |')
    print('|--------|--------|-------------|-----|-------|')
    for pos in p.get('positions', []):
        print(f\"| {pos['ticker']} | {pos['shares']} | \${pos['market_value']:,.2f} | \${pos['unrealized_pnl']:+,.2f} | {pos['unrealized_pnl_pct']*100:+.2f}% |\")
except Exception as e:
    print(f'*Portfolio data unavailable: {e}*')
" 2>/dev/null)

---

*Report compiled by AO stock-trader pipeline. This is a simulated demo — no real trades are executed.*
REPORT_EOF

echo "Report written to: $REPORT_FILE"

# Also write a symlink to latest report
ln -sf "report-$DATE.md" "$REPORTS_DIR/latest.md" 2>/dev/null || true
echo "Symlink updated: $REPORTS_DIR/latest.md -> report-$DATE.md"
