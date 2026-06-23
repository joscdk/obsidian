---
name: obsidian-notes
description: >
  Manage Jonas's Obsidian vault — process inbox notes, create/update daily notes,
  file meeting notes, maintain person docs, manage tasks, and cross-link everything.
  Use this skill whenever Jonas shares meeting notes, status updates, decisions,
  or asks to process his inbox. Also use when he asks to find or summarize
  information from past notes, or manage tasks and action items.
  Trigger on: "process inbox", "meeting with", "daily note", "what did we decide about",
  "notes from", "update notes", "my tasks", "what's on my plate", "what's due",
  "complete task", "done with", "weekly review", or any mention of notes or the vault.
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
├── Tasks/
│   ├── open.md     ← All active tasks, grouped by due date
│   └── done.md     ← Completed tasks archive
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

Each task follows this format:

```markdown
- [ ] <description> — **due: YYYY-MM-DD** — [[Project]] #actionitem
  - Source: [[source-note]]
```

Tasks with no due date omit the `due:` field and go under "Someday / No Date".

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
   - [x] <description> — **completed: YYYY-MM-DD** — **was due: YYYY-MM-DD**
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

### Frontmatter

Every new file gets YAML frontmatter:

```yaml
---
date: YYYY-MM-DD
type: daily | meeting | person | project | decision
tags: []
---
```

### Formatting

- Use `[[wikilinks]]` for all internal references
- Tags: `#actionitem`, `#decision`, `#blocker`, `#followup`
- Log timestamps: `**HH:MM** — <content>`
- New entries at the TOP of running sections (reverse chronological)
- Tasks are the exception: ordered by due date (earliest first)
- Be concise. Capture decisions, action items, and key context — not transcripts.

### Tags

| Tag           | Meaning                              |
| ------------- | ------------------------------------ |
| `#actionitem` | Task extracted to Tasks/open.md      |
| `#decision`   | A decision was made                  |
| `#blocker`    | Something is blocked                 |
| `#followup`   | Needs follow-up, not a hard deadline |

---

## Rules

- **Never delete or overwrite** existing note content (append only)
- **Exception:** `Tasks/open.md` is rewritten during reorganization
- **Never reorganize** the folder structure without being asked
- **Never create duplicate** person files (check first, case-insensitive)
- **Don't over-link** — link people, projects, and decisions, not common words
- **Always create the daily note** if it doesn't exist when appending to it
- **Use templates** from `Templates/` when creating new files
