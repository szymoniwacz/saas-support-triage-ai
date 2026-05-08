# Cursor Workflow Protocol

## Commands

### NEXT

When user writes `NEXT`:

1. Read:
   - `.cursor/rules/project.mdc`
   - `.ai/workflow/next-steps.md`
   - this file

2. Check current git state:
   - if there are uncommitted changes, STOP and ask user to review/commit first
   - do not start a new task on dirty working tree

3. Pick the next unfinished task from `.ai/workflow/next-steps.md`.

4. Before editing:
   - summarize selected task
   - list files expected to change
   - explain why this task is next

5. Implement only that task.

6. After editing:
   - run relevant specs
   - show changed files
   - summarize behavior change
   - suggest one commit message

7. Do not continue to the next task automatically.

### STATUS

When user writes `STATUS`:

- summarize current architecture
- show last completed milestone
- show next recommended task
- do not edit files

### REVIEW

When user writes `REVIEW`:

- inspect current git diff
- check correctness, architecture, tests, unnecessary files
- separate Critical / Warnings / Suggestions / Good decisions
- do not edit files

### STOP

When user writes `STOP`:

- stop editing
- summarize what changed
- list remaining risks
- do not continue
