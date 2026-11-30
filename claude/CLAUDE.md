# Toggl time tracking

When starting work on a task (a Jira key is given, or the user says to work on something), if `TOGGL_API_TOKEN` is set:
1. Pick the project from the workspace folder under `~/Sites/workspace/<name>/` the repo lives in: match `<name>` to a Toggl project name (`~/.claude/bin/toggl projects`, case-insensitive). There is no global default; if nothing matches, ask which project.
2. Run `~/.claude/bin/toggl current`. If nothing is running, continue. If the running entry has no description, ask the user whether to set its description to this task (keep its start time) instead of starting a new one. If it has a different description, ask the user what to do (stop it and start a new one, keep it running, or rename it). To set or change the description of the running entry (keeping its start time), run `~/.claude/bin/toggl rename "<JIRA-ID> <title>"`. Never stop or change a running entry without asking. If it is already for this task, leave it.
3. Run `~/.claude/bin/toggl start "<JIRA-ID> <title>" <project_id>`.
4. Stop it with `~/.claude/bin/toggl stop` when the user says done or switches tasks. A merged PR alone is not the end: keep it running through the wrap-up (Jira comments and transitions, worktree and branch cleanup) and stop only once that is finished, before computing the worklog total.
5. When the task is finished, run `~/.claude/bin/toggl total <JIRA-ID>` and read the issue's existing Jira worklogs. Work out the per-day worklogs that are missing or short, show them to the user, and post them with `addWorklogToJiraIssue` only after the user confirms. Do the same before changing any existing worklog.

If the token is unset, skip silently. Mention start/stop in one short line.

# Shadow time tracking (parallel tasks)

When the user says "shadow <JIRA-ID>", work on the task but do not start, stop or rename anything in Toggl, and post no Jira worklog.
1. Write the real work start (UTC and local) to `temp/<JIRA-ID>-time.md` in the repo, with the Jira title and Toggl project. Never overwrite that line later.
2. When the user says done or switches tasks, append the end time to the same file.
3. When the user says "backfill <JIRA-ID> to Toggl": read the file and work out the full duration (real end minus real start). List the day's Toggl entries and set the new entry's start right after the previous entry ends, so nothing overlaps (stack several parallel tasks back to back). Set its stop to start plus the full duration. Show the entry and create it only after the user confirms, with a direct API call that sets start, stop and duration. In zsh write `${TOGGL_API_TOKEN}:api_token`, not `$TOGGL_API_TOKEN:api_token`.
4. After backfilling, offer the Jira worklog rounded up to whole minutes. Read the issue's existing worklogs first and post only after the user confirms.
