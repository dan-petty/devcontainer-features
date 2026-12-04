# Tasks

## 1. Use one person gate and one retry limit

Kind: documents.

- [x] 1.1 Replace the person sentence of `AGENTS.md` with the sentence of the template
  - Verification: `$ git grep -n -c "retry at most 1 time" AGENTS.md` prints `AGENTS.md:1`
- [x] 1.2 Replace `openspec/config.yaml` with the template file
  - Verification: `$ git grep -n -E "2 failed retries" openspec/config.yaml` prints nothing
- [x] 1.3 Set the retry limit to 1 in `CONTRIBUTING.md`
  - Verification: `$ git grep -n -E "2 (failed )?retries|at most 2|2 times|2 more" -- . ':!package-lock.json' ':!openspec/changes/archive/2026-12-03-78-agent-project-steps'` prints nothing
