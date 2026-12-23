# Writing AGENTS.md and Docs Rules

- When documenting a project never use the `*.md` file as a `changelog`. Always keep the `*.md` file up-to-date with latest changes and do not fill it with the project's history. `*.md` file should always represent the latest status of the project and nothing else. Remove stale information.
- Keep documentation concise and stick to a flat structure whenever possible instead of nested sections.
- Never go in detail about implementation details in the `*.md` files. Let the code speak for itself. If you really need to take note of something, do it as a code comment where it matters.
- Do not fill `*.md` files with directory structures or file explanations. Let the folder structure speak for itself.
- Use multiple `*.md` files for different folders/sections.
- Every commit doesn't automatically mean a change in `*.md` files. Ask yourself: "If I don't note this information down, will the codebase speak for itself?" If the answer is yes, don't note it down.
- Never use em dashes.
- AGENTS.md is not a place for you to put "test results" in. AGENTS.md is not a place for you to put any kind of log for any kind of output. AGENTS.md is only used to document the project and its details.