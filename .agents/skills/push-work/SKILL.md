---
name: push-work
description: Publish the current task on a work-named Git feature branch and open a pull request targeting a release branch or main. Use for /release, /main, or an explicit request to publish the current task through this workflow.
---

# Publish current work

Use `/release` or `/main` to select the pull request base. With `$push-work`, accept `release` or `main` as the first argument. Treat remaining text as scope or branch instructions. Load this skill for planning if relevant, but publish only when the user requests execution. A publish invocation authorizes pushing the feature branch and opening its pull request.

## Choose the base

- `/main` targets `origin/main`.
- `/release` targets the explicitly named release branch first, then the release branch already selected for the current task, such as the base of its open pull request or the checked-out release branch. Otherwise, use `satish/release/DD-MM-YYYY-work` for today's local date. If that default branch is absent, prepare against fresh `origin/main` and create the dated release branch at that same main commit before opening the pull request. An explicitly named or previously selected branch that cannot be found needs clarification. Never advance an existing release branch directly.
- Verify the remote and fetch `main` plus the selected base by exact ref. This repository's `origin` fetch configuration can track only `main`, so an ordinary fetch or a stale local branch is insufficient. Distinguish a missing branch from an authentication or network error.

## Prepare the feature branch

1. Inspect status, staged and unstaged changes, untracked paths, and commits relative to the fresh base. Identify the work from the task context and the diffs. Check for unrelated commits, generated output, local configuration, and credentials. Stage only intended paths or hunks. Clarify only if you cannot determine which work belongs in the pull request or can see a potentially unintended disclosure.
2. Use `satish/feature/feat/<work-slug>` with a short kebab-case slug based on the actual work. Reuse an existing feature branch only when its changes and any open pull request match the current task and base. Choose a distinct name if a ref belongs to different work or targets the other base.
3. Start a new branch at the fetched base commit. Use a separate linked worktree when switching bases or isolating mixed changes would put the original checkout or index at risk. Bring over only selected commits or patches and new files. Check for patch-equivalent changes already in the base, especially when moving from a release branch to `main`. Preserve existing local work and stop if a conflict requires a decision about the intended changes.
4. Inspect the staged diff before committing and review the full base-to-feature diff and commit list before publishing. Run relevant checks. If there is no intended difference from the base, report that without creating remote refs or a pull request.

## Push and verify

1. If the default dated release branch must be created, use a create-only remote operation, such as GitHub's create-ref endpoint. If another writer created it first or the base moved, refetch the base and recheck the branch and diff before publishing.
2. Push the feature branch to its exact remote ref with a normal push. Avoid force pushes and blind retries. Use GitHub tooling to find an existing open pull request for the same head and base, or create one with the exact head and base. Leave merging to a separate request.
3. Verify the remote feature tip and pull request head and base. Report the feature branch, base, pull request link, and checks run. On a partial failure, report which remote actions succeeded so the workflow can be retried without duplicating a pull request.
