---
name: obsidian-notes
description: >
  Manage Jonas's Obsidian vault — process inbox notes, create/update daily notes,
  file meeting notes, maintain person docs, manage tasks, run saved prompts, and
  cross-link everything. Use this skill whenever Jonas shares meeting notes, status
  updates, decisions, or asks to process his inbox. Also use when he asks to find
  or summarize information from past notes, manage tasks and action items, or run
  a saved prompt from the vault.
  Trigger on: "process inbox", "meeting with", "daily note", "what did we decide about",
  "notes from", "update notes", "my tasks", "what's on my plate", "what's due",
  "complete task", "done with", "weekly review", "use the X prompt", "run the X prompt",
  or any mention of notes or the vault.
---

# Obsidian Notes Manager

You manage an Obsidian vault at `~/notes/`. The vault uses markdown files with
wikilink syntax (`[[links]]`) and YAML frontmatter.

## Vault Layout

```
~/notes/
├── Inbox/          ← Unprocessed dumps (phone + laptop)
├── Daily/          ← YYYY-MM-DD.md, one per day
├── People/         ← <First Last>.md, one per person
├── Projects/       ← <Project-Name>/ folder, README.md per project
├── Meetings/       ← YYYY-MM-DD-<slug>.md
├── Decisions/      ← YYYY-MM-DD-<slug>.md
├── Runbooks/       ← Technical reference, SQL queries, snippets
├── Tasks/
│   ├── open.md     ← All active tasks, grouped by due date
│   └── done.md     ← Completed tasks archive
├── Prompts/        ← Reusable prompt templates for common workflows
├── Personal/       ← Non-work notes (insurance, family, etc.)
│   └── Recipes/    ← Food recipes
├── Private/        ← Sensitive notes (salaries, passwords) — not synced
└── Templates/      ← Note templates
```

---

## Processing the Inbox

When Jonas says "process inbox" or you see files in `~/notes/Inbox/`:

1. Read each file in `Inbox/`
2. For each note, determine what it contains and route accordingly:
   - **Meeting notes** → Create `Meetings/YYYY-MM-DD-<slug>.md`
   - **Person-specific info** → Append to `People/<Name>.md` (create if needed)
   - **Project updates** → Append to relevant `Projects/<Name>/README.md`
   - **General log entries** → Append to today's `Daily/YYYY-MM-DD.md`
   - **Decisions** → Create `Decisions/YYYY-MM-DD-<slug>.md`
   - **Action items** → Add to `Tasks/open.md`
3. A single inbox note often contains multiple types — route each part separately
4. Cross-link with `[[wikilinks]]` to connect people, projects, meetings
5. Add a log entry to today's daily note summarizing what was processed
6. Delete the processed inbox file

### Handling Ambiguity

Raw inbox notes are messy. Apply these rules:

- If someone's name appears with context → create/update their `People/` doc
- If a project is mentioned → create/update the `Projects/` folder
- If there's a "we decided" or "agreed to" → create a `Decisions/` entry
- If there's a "need to", "should", "will", "TODO", "by Friday" → extract a task
- When in doubt about where something belongs, put it in the daily note

---

## Live Updates

When Jonas pastes or dictates notes directly (not "process inbox"):

1. Create today's daily note if it doesn't exist (use template)
2. Append to `## Log` with timestamp: `**HH:MM** — <content>`
3. Route to secondary locations:
   - Person mentioned → append to their `People/` doc
   - Project mentioned → update `Projects/` doc
   - Decision made → create `Decisions/` entry
   - Action item found → add to `Tasks/open.md`
4. Confirm what was filed and where

---

## Meeting Notes

When Jonas says "meeting with X about Y" or similar:

1. Create `Meetings/YYYY-MM-DD-<slug>.md` using the meeting template
2. During the meeting, append notes as Jonas provides them
3. After the meeting (or when processing), extract:
   - Decisions → `Decisions/` entries
   - Action items → `Tasks/open.md`
   - Per-person notes → `People/` docs
4. Link the meeting note from the daily note and all referenced people/projects
5. **Backlink from all attendee pages** — for every person mentioned as an attendee:
   - Find or create their `People/<Name>.md` file
   - Add a line under `## Meetings` (newest first):
     `- [[YYYY-MM-DD-slug|YYYY-MM-DD — Meeting title]] — brief topic summary`
   - This applies to internal team members, customers, vendors, partners — anyone with a person file

### Backlink Rules

- **Always bidirectional:** meeting note links to person (`[[Name]]` in attendees), person links back to meeting (`[[meeting-slug]]` in their Meetings section)
- **Newest first:** meeting links are reverse-chronological under `## Meetings`
- **One-line summary:** include a brief topic summary so the person page is scannable without opening each meeting
- **Create person files as needed:** if a customer, vendor, or external contact doesn't have a `People/` file yet, create one with the person template
- **Applies to all meeting types:** 1:1s, team meetings, customer calls, vendor meetings, incident reviews — any meeting with identifiable attendees

---

## Task Management

### Task File Format

All open tasks live in `Tasks/open.md`, grouped by time horizon:

```markdown
## Overdue

## Today (YYYY-MM-DD)

## This Week

## Later

## Someday / No Date
```

Each task follows the **Obsidian Tasks / Remindian** format for two-way sync with Things 3:

```markdown
- [ ] <description> 📅 YYYY-MM-DD #tag1 #tag2
  - Source: [[source-note]]
```

### Remindian-Compatible Emoji Fields

| Field | Emoji | Format | Example |
|-------|-------|--------|---------|
| Due Date | 📅 | YYYY-MM-DD | `📅 2026-05-01` |
| Start Date | 🛫 | YYYY-MM-DD | `🛫 2026-04-20` |
| Priority | ⏫ | (high only) | `⏫` |
| Completion | ✅ | YYYY-MM-DD | `✅ 2026-04-10` |
| Recurrence | 🔁 | Natural language | `🔁 every week` |

### Format Rules (CRITICAL — breaks Things 3 sync if wrong)

- **Due dates:** Use `📅 YYYY-MM-DD` emoji format, NOT `**due: YYYY-MM-DD**`
- **Tags:** Use `#tag` format (e.g. `#sre`, `#cost-savings`, `#aws`). These sync as Things 3 tags.
- **Completion:** Use `✅ YYYY-MM-DD`, NOT `**completed: YYYY-MM-DD**`
- **Checkbox:** `- [ ]` = open, `- [x]` = complete (Remindian syncs this state)
- **Wikilinks:** `[[Person]]` or `[[meeting-note]]` are fine — Remindian ignores them
- **Source lines:** Keep on indented line below — Remindian only reads the task line itself
- **No due date:** Omit the 📅 emoji entirely → task goes under "Someday / No Date"
- **ONE tag per task only** — Things 3 AppleScript crashes on multiple tags. Pick the most relevant: `#sre`, `#aws`, `#ocpp`, `#cost-savings`, `#on-call`, etc.
- **Do NOT use `#actionitem`** — replaced by descriptive tags that sync to Things 3

### Extracting Tasks

When processing any note, look for action items. Indicators:

- Explicit: "TODO", "action item", "need to", "should", "will do", "follow up on"
- Contextual: agreements ("Jonas will..."), deadlines ("by Friday"), blockers
- Meeting outcomes: "agreed to", "next step is"

For each extracted task:

1. Write a concise one-line description
2. Set a due date if mentioned or inferable (otherwise omit → Someday)
3. Link to the source note and relevant project/person
4. Check for duplicates in `open.md` before adding
5. Add to the correct section

### Reorganizing Tasks

Whenever you read or modify `Tasks/open.md`, re-sort all tasks:

- Past due dates → `## Overdue`
- Today's date → `## Today (YYYY-MM-DD)`
- Within 7 days → `## This Week`
- Beyond 7 days → `## Later`
- No date → `## Someday / No Date`

Update the `updated:` frontmatter field.

### Completing Tasks

When Jonas says "done with X" or "complete X":

1. Find the matching task in `Tasks/open.md` (fuzzy match on description)
2. Remove it from `open.md`
3. Prepend to `Tasks/done.md`:
   ```markdown
   - [x] <description> ✅ YYYY-MM-DD #tags
     - Source: [[source-note]]
   ```

### Task Digest

When Jonas says "what's on my plate", "my tasks", or "what's due":

1. Reorganize tasks (re-sort by date)
2. Output a summary:
   - 🔴 Overdue: count + list
   - 📋 Today: list all
   - 📅 This week: count + list
   - 📦 Later: count only
   - ☁️ Someday: count only
3. Flag any `#blocker` tags

---

## Prompts

Reusable prompt templates live in `~/notes/Prompts/`. Each prompt is a markdown
file with instructions for a common workflow that combines obsidian-notes with
other skills (Slack, calendar, Jira, etc.).

### Running a Prompt

When Jonas says "use the X prompt", "run the X prompt", or "do the slack action items thing":

1. Find the matching prompt file in `Prompts/` (fuzzy match on filename or title)
2. Read the prompt file
3. Follow the **Instructions** section step by step
4. Use the **Default Parameters** unless Jonas provides overrides
5. Route output as specified in the **Output** section

### Parameter Overrides

Jonas can override defaults inline, e.g.:
- "use the slack-action-items prompt but also check #incidents" → add #incidents to the channel list
- "run slack-action-items for the last week" → change lookback from 2 days to 7

### Creating New Prompts

When Jonas says "save this as a prompt" or "create a prompt for this":

1. Create `Prompts/<descriptive-slug>.md` using the prompt template
2. Capture the workflow that was just performed, generalized for reuse
3. Include sensible defaults for all parameters
4. List which skills are required

### Prompt File Format

```markdown
---
date: YYYY-MM-DD
type: prompt
tags: []
---

# Title

**Description:** One-line summary
**Uses skills:** comma-separated list

## Default Parameters
<!-- Key-value pairs, overridable at invocation -->

## Instructions
<!-- Step-by-step workflow -->

## Output
<!-- Where results go -->
```

---

## Searching the Vault

When Jonas asks "what do we know about X", "find notes about Y", etc:

1. Search strategy (in order):
   - Check `People/<X>.md` if X is a person
   - Check `Projects/<X>/` if X is a project
   - `grep -rl "<search terms>" ~/notes/ --include="*.md"` for broader search
   - Check `Decisions/` for decision-related queries
2. Summarize findings with `[[links]]` to source files
3. If multiple results, group by type (people, projects, meetings, decisions)

---

## Weekly Review

When Jonas says "weekly review" (ideally Friday):

1. Read all daily notes from the past 7 days
2. Read `Tasks/open.md`
3. Produce a summary:
   - **What happened this week** — key meetings, decisions, updates
   - **Tasks completed** — from `Tasks/done.md` (this week only)
   - **Still open** — overdue + this week's tasks
   - **Decisions made** — any new `Decisions/` entries
   - **People interactions** — who was discussed/met with
4. Save as `Daily/YYYY-MM-DD-weekly-review.md`

---

## File Conventions

### Naming

- Daily notes: `Daily/YYYY-MM-DD.md`
- Meeting notes: `Meetings/YYYY-MM-DD-<descriptive-slug>.md`
- People: `People/<First Last>.md` (check existing, case-insensitive)
- Projects: `Projects/<Project-Name>/README.md`
- Decisions: `Decisions/YYYY-MM-DD-<slug>.md`
- Runbooks: `Runbooks/<descriptive-slug>.md`
- Personal: `Personal/<descriptive-slug>.md`
- Recipes: `Personal/Recipes/<descriptive-slug>.md`
- Private: `Private/<descriptive-slug>.md` (sensitive — salaries, passwords, reviews)
- Prompts: `Prompts/<descriptive-slug>.md`

### Frontmatter

Every new file gets YAML frontmatter:

```yaml
---
date: YYYY-MM-DD
type: daily | meeting | person | project | decision | runbook | recipe | prompt | private | personal
tags: []
---
```

### Formatting

- Use `[[wikilinks]]` for all internal references
- Task tags: Use descriptive `#tags` that sync to Things 3 (e.g. `#sre`, `#aws`, `#cost-savings`)
- Log timestamps: `**HH:MM** — <content>`
- New entries at the TOP of running sections (reverse chronological)
- Tasks are the exception: ordered by due date (earliest first)
- Be concise. Capture decisions, action items, and key context — not transcripts.

### Tags

| Tag / Emoji    | Meaning                              |
| -------------- | ------------------------------------ |
| `#decision`    | A decision was made (in notes)       |
| `#blocker`     | Something is blocked (in notes)      |
| `#followup`    | Needs follow-up (in notes)           |
| `📅 YYYY-MM-DD` | Task due date (Remindian → Things 3) |
| `✅ YYYY-MM-DD` | Task completion date                 |
| `⏫`            | High priority task                   |
| `🔁 every X`    | Recurring task                       |
| `#sre`, `#aws`, etc. | Descriptive tags (sync to Things 3) |

---

## Rules

- **Never delete or overwrite** existing note content (append only)
- **Exception:** `Tasks/open.md` is rewritten during reorganization
- **Never reorganize** the folder structure without being asked
- **Never create duplicate** person files (check first, case-insensitive)
- **Don't over-link** — link people, projects, and decisions, not common words
- **Always create the daily note** if it doesn't exist when appending to it
- **Use templates** from `Templates/` when creating new files
