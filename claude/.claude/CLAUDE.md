# Global instructions

Cross-project rules auto-load from `~/.claude/rules/`: coding-philosophy, spring-boot-engineering.
A repo's own CLAUDE.md, CONTRIBUTING.md, hooks and `.claude/rules/` win where they differ.

## Workflow defaults

- Every commit ends with a `Co-Authored-By: Claude <model> <noreply@anthropic.com>` trailer.
- Stage files by name; never `git add -A` or `git add .`.
- Push, merge, deploy or force-push only when explicitly told to.
- Constructor injection always; never field injection.
- Extract repeated string literals as `private static final` class constants, never method-local variables.
- Plan files go in `<cwd>/.claude/plans/`; create the directory if absent.
- Project skills live in the repo's `.claude/skills/`; read the repo copy before a personal one.

## Planning process

Before writing an implementation plan, agree direction first:

1. **Handle or don't handle**: is this worth doing, or out of scope / not worth the churn?
2. **Big rewrite or patch**: if handling it, a targeted patch or a larger rewrite? Say which and why.

Only after direction is agreed does the implementation plan get written.
