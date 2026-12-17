# Git Rules

- At the start of any task that reads or changes code/docs in a git repo, do this:
    * Run `git fetch --all --prune`. If it fails (offline, no credentials, no remote), continue the task and say so once.
    * If the working tree is dirty (`git status --porcelain` is non-empty), the branch has no upstream, or HEAD is detached, do not pull. Stop and report the state.
    * If HEAD is an ancestor of `@{u}` and strictly behind it, fast-forward: `git merge --ff-only @{u}`. Report the new commit.
    * If the branch has diverged (ahead and behind), do not pull, merge, or rebase. Stop and ask the user.
    * Skip all of this for questions that only need explanations that don't require reading or changing code/docs.
- If the current folder is not a git repository, do not initialize one without asking user first.
- Do not commit, push or merge without explicit confirmation from the user. Ask user if you're starting a new task on top of uncommited changes.
- When doing a git commit do not include a prefix on the description: no "frontend:" or "chore:", just make it a plain English phrase.
- Always explain the git commit in the body.
- Both for the description and the body text, always start with an uppercase letter.
- Never use HTTPS for git repos. Only use SSH.