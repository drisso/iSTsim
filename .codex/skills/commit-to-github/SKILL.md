---
name: commit-to-github
description: Commit local repository changes and optionally push them to GitHub with Davide Risso as the Git author. Use when Codex is asked to commit, save, checkpoint, or push changes to GitHub while preserving Davide Risso and risso.davide@gmail.com as author identity and explicitly disclosing the AI agent used to produce the code.
---

# Commit to GitHub

## Overview

Use this skill to create Git commits authored by Davide Risso
`<risso.davide@gmail.com>` while making AI assistance explicit in the commit
message. The default disclosure should be as specific and truthful as the
current runtime allows, for example `OpenAI Codex (GPT-5, Codex CLI/API coding
agent)`.

## Workflow

1. Read repository instructions first, including `AGENTS.md` and `README.md`
   when present.
2. Confirm the working directory is a Git repository:

```bash
git rev-parse --show-toplevel
```

3. Inspect changes before staging:

```bash
git status --short
git diff --stat
git diff
```

4. Stage only changes relevant to the user's request. Do not stage unrelated
   user work unless the user explicitly asked to commit all changes.
5. Run tests or verification appropriate to the change before committing. If no
   tests are available or they were skipped, say so in the commit body or final
   response.
6. Prefer the helper script to make author metadata and AI disclosure
   consistent:

```bash
.codex/skills/commit-to-github/scripts/commit_to_github.sh \
  --message "Short imperative subject" \
  --body "What changed and how it was verified."
```

7. Push only when the user asked for GitHub publication or approved it:

```bash
.codex/skills/commit-to-github/scripts/commit_to_github.sh \
  --message "Short imperative subject" \
  --body "What changed and how it was verified." \
  --push
```

8. If the changes are not already staged and the user asked to commit all
   changes, use `--stage-all`. Otherwise stage explicit paths yourself before
   invoking the script.

## Commit Message Rules

- Use a concise imperative subject.
- Include a body that explains the meaningful changes and verification.
- Include an explicit AI disclosure trailer. The helper adds one by default:

```text
AI-assisted-by: OpenAI Codex (GPT-5, Codex CLI/API coding agent)
```

- Do not use `Co-authored-by` for the AI agent unless the user explicitly asks;
  the requested author is Davide Risso.
- Do not misidentify the AI system. If the exact model or surface is unknown,
  use the most specific truthful label available, such as `OpenAI Codex`.

## Helper Script

The helper commits currently staged changes by default:

```bash
.codex/skills/commit-to-github/scripts/commit_to_github.sh --message "Add package checks"
```

Useful options:

- `--body TEXT`: add commit body text before the AI trailer.
- `--agent TEXT`: override the AI disclosure string when the current agent is
  known more precisely.
- `--stage-all`: stage all tracked and untracked changes before committing.
- `--push`: push `HEAD` to the current branch on the selected remote.
- `--remote NAME`: choose a remote; default is `origin`.
- `--branch NAME`: choose the remote branch; default is the current branch.
- `--dry-run`: print the planned actions and generated message without
  committing.

## Guardrails

- Never amend, rebase, force-push, reset, or delete branches unless the user
  explicitly asks for that operation.
- Do not push to a remote unless it is GitHub or the user explicitly accepts the
  remote target.
- Stop if there are no staged changes, unless `--stage-all` is supplied.
- Stop if the repository has unresolved merge conflicts.
- Report the commit SHA and push target after a successful commit or push.

## Resources

- `scripts/commit_to_github.sh`: create a Davide-authored commit with an AI
  disclosure trailer and optionally push it to GitHub.
