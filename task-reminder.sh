#!/bin/bash
# task-reminder.sh — Post overdue + today's tasks from your Obsidian vault to Slack.
#
# Usage:
#   ./task-reminder.sh --setup        Store your Slack webhook URL (run once)
#   ./task-reminder.sh                Post the digest (use this from cron)
#   VAULT=~/notes ./task-reminder.sh  Override the vault path (default: ~/notes)
#
# Cron (weekdays at 08:30):
#   30 8 * * 1-5 ~/scripts/task-reminder.sh

set -euo pipefail

VAULT="${VAULT:-$HOME/notes}"
OPEN_TASKS="$VAULT/Tasks/open.md"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/task-reminder"
WEBHOOK_FILE="$CONFIG_DIR/webhook"

# ── Setup ─────────────────────────────────────────────────────────

if [[ "${1:-}" == "--setup" ]]; then
  echo "Create an incoming webhook at: https://api.slack.com/messaging/webhooks"
  read -rp "Paste your Slack webhook URL: " url
  if [[ "$url" != https://hooks.slack.com/* ]]; then
    echo "✗ That doesn't look like a Slack webhook URL." >&2
    exit 1
  fi
  mkdir -p "$CONFIG_DIR"
  printf '%s\n' "$url" >"$WEBHOOK_FILE"
  chmod 600 "$WEBHOOK_FILE"
  echo "✓ Saved webhook to $WEBHOOK_FILE"
  echo "  Test it now with: $0"
  exit 0
fi

# ── Preconditions ─────────────────────────────────────────────────

if [[ ! -f "$WEBHOOK_FILE" ]]; then
  echo "✗ No webhook configured. Run: $0 --setup" >&2
  exit 1
fi
if [[ ! -f "$OPEN_TASKS" ]]; then
  echo "✗ No task file at $OPEN_TASKS" >&2
  exit 1
fi

WEBHOOK_URL="$(cat "$WEBHOOK_FILE")"

# ── Extract the Overdue and Today sections ───────────────────────
# Pull the task lines (- [ ] ...) that fall under those two headings.

extract_section() {
  # $1 = heading prefix to match (e.g. "## Overdue", "## Today")
  awk -v want="$1" '
    /^## / { inside = (index($0, want) == 1) }
    inside && /^- \[ \]/ { print }
  ' "$OPEN_TASKS"
}

overdue="$(extract_section "## Overdue")"
today="$(extract_section "## Today")"

# ── Build the message ─────────────────────────────────────────────

message="*🗓️ Tasks for today*"
if [[ -n "$overdue" ]]; then
  message+=$'\n\n*🔴 Overdue*\n'"$overdue"
fi
if [[ -n "$today" ]]; then
  message+=$'\n\n*📋 Today*\n'"$today"
fi
if [[ -z "$overdue" && -z "$today" ]]; then
  message+=$'\n\n✅ Nothing overdue or due today. Enjoy!'
fi

# ── Post to Slack ─────────────────────────────────────────────────

payload="$(printf '%s' "$message" | python3 -c 'import json,sys; print(json.dumps({"text": sys.stdin.read()}))')"

curl -fsS -X POST -H 'Content-Type: application/json' \
  --data "$payload" \
  "$WEBHOOK_URL" >/dev/null

echo "✓ Posted task digest to Slack"
