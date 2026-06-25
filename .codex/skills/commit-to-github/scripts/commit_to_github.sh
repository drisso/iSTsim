#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'USAGE'
Usage: commit_to_github.sh --message SUBJECT [options]

Create a Git commit authored by Davide Risso with an explicit AI-agent
disclosure in the commit message, then optionally push it to GitHub.

Options:
  --message SUBJECT             Commit subject. Required.
  --body TEXT                   Commit body text before the AI disclosure.
  --agent TEXT                  AI disclosure label.
                                Default: OpenAI Codex (GPT-5, Codex CLI/API coding agent)
  --repo-dir DIR                Git repository directory. Default: current directory.
  --stage-all                   Stage all tracked and untracked changes before committing.
  --push                        Push HEAD to the selected remote and branch after commit.
  --remote NAME                 Remote to push to. Default: origin.
  --branch NAME                 Branch to push HEAD to. Default: current branch.
  --allow-non-github-remote     Allow --push to a remote URL that does not mention github.com.
  --dry-run                     Print planned actions and generated commit message only.
  -h, --help                    Show this help.

Examples:
  commit_to_github.sh --message "Add package checks" --body "Adds validation workflow."
  commit_to_github.sh --message "Update docs" --stage-all --push
USAGE
}

author_name="Davide Risso"
author_email="risso.davide@gmail.com"
default_agent="OpenAI Codex (GPT-5, Codex CLI/API coding agent)"

repo_dir="."
subject=""
body=""
agent="$default_agent"
stage_all="false"
push_after_commit="false"
remote="origin"
branch=""
allow_non_github_remote="false"
dry_run="false"
msg_file=""

cleanup() {
    if [ -n "$msg_file" ] && [ -f "$msg_file" ]; then
        rm -f "$msg_file"
    fi
}
trap cleanup EXIT

die() {
    echo "ERROR: $*" >&2
    exit 2
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --message)
            [ "$#" -ge 2 ] || die "--message requires a value"
            subject="$2"
            shift 2
            ;;
        --body)
            [ "$#" -ge 2 ] || die "--body requires a value"
            body="$2"
            shift 2
            ;;
        --agent)
            [ "$#" -ge 2 ] || die "--agent requires a value"
            agent="$2"
            shift 2
            ;;
        --repo-dir)
            [ "$#" -ge 2 ] || die "--repo-dir requires a value"
            repo_dir="$2"
            shift 2
            ;;
        --stage-all)
            stage_all="true"
            shift
            ;;
        --push)
            push_after_commit="true"
            shift
            ;;
        --remote)
            [ "$#" -ge 2 ] || die "--remote requires a value"
            remote="$2"
            shift 2
            ;;
        --branch)
            [ "$#" -ge 2 ] || die "--branch requires a value"
            branch="$2"
            shift 2
            ;;
        --allow-non-github-remote)
            allow_non_github_remote="true"
            shift
            ;;
        --dry-run)
            dry_run="true"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "Unknown option: $1"
            ;;
    esac
done

[ -n "$subject" ] || die "--message is required"

case "$subject" in
    *$'\n'*|*$'\r'*)
        die "--message must be a single-line commit subject"
        ;;
esac

case "$agent" in
    *$'\n'*|*$'\r'*)
        die "--agent must be a single line"
        ;;
esac

command -v git >/dev/null 2>&1 || die "git is not available on PATH"
[ -d "$repo_dir" ] || die "repository directory does not exist: $repo_dir"

repo_root="$(git -C "$repo_dir" rev-parse --show-toplevel 2>/dev/null)" ||
    die "not a Git repository: $repo_dir"

cd "$repo_root"

if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
    die "repository has unresolved merge conflicts"
fi

msg_file="$(mktemp "${TMPDIR:-/tmp}/commit-message.XXXXXX")"
{
    printf '%s\n\n' "$subject"
    if [ -n "$body" ]; then
        printf '%s\n\n' "$body"
    fi
    printf 'AI-assisted-by: %s\n' "$agent"
} >"$msg_file"

if [ "$dry_run" = "true" ]; then
    echo "Repository: $repo_root"
    echo "Author: $author_name <$author_email>"
    echo "Stage all: $stage_all"
    echo "Push: $push_after_commit"
    if [ "$push_after_commit" = "true" ]; then
        echo "Remote: $remote"
        echo "Branch: ${branch:-<current branch>}"
    fi
    echo
    echo "Commit message:"
    cat "$msg_file"
    exit 0
fi

if [ "$stage_all" = "true" ]; then
    git add -A
fi

if git diff --cached --quiet --exit-code; then
    die "no staged changes to commit"
fi

GIT_AUTHOR_NAME="$author_name" \
GIT_AUTHOR_EMAIL="$author_email" \
GIT_COMMITTER_NAME="$author_name" \
GIT_COMMITTER_EMAIL="$author_email" \
git commit --author="$author_name <$author_email>" -F "$msg_file"

commit_sha="$(git rev-parse HEAD)"
echo "Created commit: $commit_sha"
echo "Author: $author_name <$author_email>"

if [ "$push_after_commit" = "true" ]; then
    if [ -z "$branch" ]; then
        branch="$(git symbolic-ref --quiet --short HEAD)" ||
            die "cannot infer branch from detached HEAD; pass --branch"
    fi

    remote_url="$(git remote get-url "$remote" 2>/dev/null)" ||
        die "remote not found: $remote"

    if [ "$allow_non_github_remote" != "true" ]; then
        case "$remote_url" in
            *github.com*) ;;
            *)
                die "remote '$remote' does not appear to be GitHub: $remote_url"
                ;;
        esac
    fi

    git push "$remote" "HEAD:$branch"
    echo "Pushed to: $remote $branch"
fi
