#!/bin/bash
# setup-vault.sh — Bootstrap an Obsidian vault with full structure and templates
# Usage: ./setup-vault.sh [vault-path]
#   Default vault path: ~/notes

set -euo pipefail

VAULT="${1:-$HOME/notes}"

echo "Creating Obsidian vault at: $VAULT"
echo ""

# ── Folder structure ──────────────────────────────────────────────

mkdir -p "$VAULT"/{Inbox,Daily,People,Projects,Meetings,Decisions,Runbooks,Tasks,Prompts,Personal/Recipes,Private,Templates}

# ── Templates ─────────────────────────────────────────────────────

cat >"$VAULT/Templates/daily.md" <<'TEMPLATE'
---
date: {{date}}
type: daily
tags: []
---

# {{date}}

## Summary


## Log


## Tasks

TEMPLATE

cat >"$VAULT/Templates/meeting.md" <<'TEMPLATE'
---
date: {{date}}
type: meeting
tags: []
---

# {{title}} — {{date}}

**Attendees:**
**Project:** [[]]

## Notes


## Decisions


## Action Items

TEMPLATE

cat >"$VAULT/Templates/person.md" <<'TEMPLATE'
---
type: person
tags: []
---

# {{name}}

**Role:**
**Team:**

## Running Notes


## Open Topics

TEMPLATE

cat >"$VAULT/Templates/decision.md" <<'TEMPLATE'
---
date: {{date}}
type: decision
status: decided
tags: []
---

# {{title}}

## Problem


## Options Considered


## Decision


## Rationale

TEMPLATE

cat >"$VAULT/Templates/project.md" <<'TEMPLATE'
---
type: project
status: active
tags: []
---

# {{title}}

## Overview


## Key People


## Open Questions


## Log

TEMPLATE

cat >"$VAULT/Templates/runbook.md" <<'TEMPLATE'
---
date: {{date}}
type: runbook
tags: []
---

# {{title}}

## When to use


## Steps


## Snippets / Queries

TEMPLATE

cat >"$VAULT/Templates/recipe.md" <<'TEMPLATE'
---
date: {{date}}
type: recipe
tags: []
---

# {{title}}

**Servings:**
**Time:**

## Ingredients


## Steps

TEMPLATE

cat >"$VAULT/Templates/prompt.md" <<'TEMPLATE'
---
date: {{date}}
type: prompt
tags: []
---

# {{title}}

**Description:** One-line summary
**Uses skills:** comma-separated list

## Default Parameters
<!-- Key-value pairs, overridable at invocation -->

## Instructions
<!-- Step-by-step workflow -->

## Output
<!-- Where results go -->

TEMPLATE

# ── Tasks seed files ─────────────────────────────────────────────

cat >"$VAULT/Tasks/open.md" <<TASKS
---
type: tasks
updated: $(date +%Y-%m-%d)
---

# Open Tasks

## Overdue


## Today ($(date +%Y-%m-%d))


## This Week


## Later


## Someday / No Date

TASKS

cat >"$VAULT/Tasks/done.md" <<'TASKS'
---
type: tasks-archive
---

# Completed Tasks

TASKS

# ── Obsidian config ──────────────────────────────────────────────

mkdir -p "$VAULT/.obsidian"

# Daily notes plugin config
cat >"$VAULT/.obsidian/daily-notes.json" <<'CONFIG'
{
  "folder": "Daily",
  "format": "YYYY-MM-DD",
  "template": "Templates/daily"
}
CONFIG

# Enable core plugins (daily notes + templates)
cat >"$VAULT/.obsidian/core-plugins.json" <<'CONFIG'
[
  "file-explorer",
  "global-search",
  "switcher",
  "graph",
  "backlink",
  "tag-pane",
  "page-preview",
  "daily-notes",
  "templates",
  "command-palette",
  "editor-status",
  "starred",
  "outline"
]
CONFIG

# Templates plugin config
cat >"$VAULT/.obsidian/templates.json" <<'CONFIG'
{
  "folder": "Templates",
  "dateFormat": "YYYY-MM-DD",
  "timeFormat": "HH:mm"
}
CONFIG

# ── Done ─────────────────────────────────────────────────────────

echo "✓ Created folder structure"
echo "  Inbox/  Daily/  People/  Projects/  Meetings/  Decisions/  Runbooks/"
echo "  Tasks/  Prompts/  Personal/  Personal/Recipes/  Private/"
echo ""
echo "✓ Created templates"
echo "  daily.md  meeting.md  person.md  decision.md  project.md"
echo "  runbook.md  recipe.md  prompt.md"
echo ""
echo "✓ Created task files"
echo "  Tasks/open.md  Tasks/done.md"
echo ""
echo "✓ Created Obsidian config"
echo "  Daily notes plugin configured (folder: Daily, template: Templates/daily)"
echo ""
echo "Next steps:"
echo "  1. Open Obsidian → Open folder as vault → $VAULT"
echo "  2. Verify Daily notes and Templates are enabled in Settings → Core plugins"
echo "  3. Set up Obsidian Sync (or iCloud) for phone access"
echo "  4. Copy obsidian-notes/SKILL.md to your Claude Code skills directory"
echo "  5. Run task-reminder.sh --setup for Slack notifications"
