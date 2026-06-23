# Obsidian + Claude Code Note System

A personal knowledge management system where you dump raw thoughts into Obsidian
and Claude Code organizes everything — notes, meeting logs, tasks, and daily digests.

## What's in This Package

| File | What it does |
|---|---|
| `setup-vault.sh` | Creates the vault folder structure and all templates |
| `SKILL.md` | Claude Code skill — drop into your skills directory |
| `task-reminder.sh` | Cron script that posts your daily task digest to Slack |

## Quick Start

### 1. Create the vault

```bash
chmod +x setup-vault.sh
./setup-vault.sh ~/notes
```

### 2. Open in Obsidian

- Open Obsidian → "Open folder as vault" → select `~/notes`
- Go to Settings → Core plugins → enable **Daily notes**
- Daily notes settings: folder = `Daily`, template = `Templates/daily`, date format = `YYYY-MM-DD`

### 3. Set up sync (phone access)

**Obsidian Sync** (~$4/mo) is the most reliable option:
- Settings → Sync → sign in → enable on both laptop and phone
- On iOS: install Obsidian, sign in to Sync, open the same vault

**iCloud alternative** (free but occasionally flaky):
- Move your vault into `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/`
- On iOS: Obsidian will detect iCloud vaults automatically

### 4. Install the Claude Code skill

```bash
# Adjust the path to wherever your Claude Code skills live
mkdir -p ~/.claude/skills/obsidian-notes
cp SKILL.md ~/.claude/skills/obsidian-notes/SKILL.md
```

Make sure your Claude Code config includes the skills directory. The skill
expects the vault at `~/notes/` — edit the path in SKILL.md if yours differs.

### 5. Set up Slack reminders

```bash
chmod +x task-reminder.sh
cp task-reminder.sh ~/scripts/task-reminder.sh
~/scripts/task-reminder.sh --setup
```

It will ask for your Slack webhook URL. Create one at:
https://api.slack.com/messaging/webhooks

Then add the cron job:
```bash
crontab -e
# Add this line (weekdays at 08:30):
30 8 * * 1-5 ~/scripts/task-reminder.sh
```

## Vault Structure

```
~/notes/
├── Inbox/              ← Dump raw notes here (phone or laptop)
├── Daily/              ← Auto-created daily notes (YYYY-MM-DD.md)
├── People/             ← One file per person (running 1:1 notes)
├── Projects/           ← Folder per project
├── Meetings/           ← Meeting notes by date
├── Decisions/          ← Important decisions with rationale
├── Runbooks/           ← Technical reference, queries, snippets
├── Tasks/
│   ├── open.md         ← All active tasks, grouped by due date
│   └── done.md         ← Completed tasks archive
├── Prompts/            ← Reusable prompt templates for common workflows
├── Personal/           ← Non-work notes (insurance, family, etc.)
│   └── Recipes/        ← Food recipes
├── Private/            ← Sensitive notes (salaries, passwords) — not synced
└── Templates/          ← Note templates (used by Obsidian + Claude Code)
```

## Daily Workflow

### On your phone (Obsidian mobile)

Open Obsidian → new note in `Inbox/` → dump raw text. Don't format, don't
organize, just capture. Examples:

> standup - X is blocked on CDC pipeline, Y shipped the webhook refactor,
> I need to write the Envoy migration plan by Friday

> 1:1 with Z - they want to move to the platform team, we agreed to discuss
> with [manager] next week. also mentioned the k8s RBAC issue is still open

> idea: should we add a health check endpoint to the SSE service?

### On your laptop (Claude Code)

```
> process inbox
```

Claude Code reads everything in `Inbox/`, files it into the right places
(daily note, meeting notes, people docs, tasks), cross-links, and deletes
the processed inbox files.

Other commands:
```
> what's on my plate                  # task digest
> meeting with X about Y              # live meeting note
> we decided to go with Envoy         # creates a decision record
> done with the migration plan        # completes a task
> what do we know about X             # searches the vault
> use the X prompt                    # runs a saved prompt from Prompts/
```

### At 08:30 (automatic)

The cron job posts your overdue + today's tasks to Slack so you see them
when you start your day.

## Tasks & Tags

Tasks use the **Obsidian Tasks / Remindian** emoji format so they two-way sync
with Things 3:

```markdown
- [ ] Write the Envoy migration plan 📅 2026-06-27 #sre
  - Source: [[2026-06-23]]
```

| Field | Emoji | Example |
|---|---|---|
| Due date | 📅 | `📅 2026-06-27` |
| Completion | ✅ | `✅ 2026-06-23` |
| High priority | ⏫ | `⏫` |
| Recurrence | 🔁 | `🔁 every week` |

> **One tag per task only** — the Things 3 sync crashes on multiple tags. Use a
> descriptive tag (`#sre`, `#aws`, `#cost-savings`), not `#actionitem`.

Note tags (used in the body of notes, not on tasks):

| Tag | Meaning |
|---|---|
| `#decision` | A decision was made |
| `#blocker` | Something is blocked |
| `#followup` | Needs follow-up but not a hard task |

## Tips

- **Start small.** Use Inbox + Daily notes for the first week. Add project
  folders as they become natural.
- **Don't pre-create people/project files.** Let Claude Code create them the
  first time they come up.
- **Review `Tasks/open.md` on your phone** when you have a few minutes. It's
  the single view of everything you owe.
- **Weekly review:** On Friday, ask Claude Code "weekly review" — it'll
  summarize the week's daily notes, flag open tasks, and note any decisions made.
