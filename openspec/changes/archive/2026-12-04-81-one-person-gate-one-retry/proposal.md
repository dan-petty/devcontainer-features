# Proposal: #81

## Why

A review of the instruction rewrites found 4 defects that pull request #80 (#78) left in this repository (#81):

- `AGENTS.md` lists 3 person steps. The template sentence of dan-petty/devops-cli lists 7.
- `openspec/config.yaml` says "2 failed retries" and lists 4 person steps. The merged template of dan-petty/github-workflows (#160) says 1 retry and lists 7 steps.
- The section Release of `CONTRIBUTING.md` allows 2 more checks. The limit is 1 retry (SECURITY.md of devops-cli, Agent Steps).
- The body of #80 says that `AGENTS.md` keeps a provider-login gate. The text had no such gate.

## What Changes

- Replace the person sentence of `AGENTS.md` with the sentence of `src/devops_cli/templates/AGENTS.md.j2` of dan-petty/devops-cli (#8322). A person keeps 7 steps. A second agent in a separate session reviews each agent step. The retry limit is 1.
- Replace `openspec/config.yaml` with `templates/repository/openspec/config.yaml` of dan-petty/github-workflows at its default branch. The line `Product: <one line: ...>` stays a placeholder.
- In the section Release of `CONTRIBUTING.md`, set the limit to 1 more check, 1 hour later, then stop.
- Leave the archived change `78-agent-project-steps` as it is. An archive records the merged change. This change gives the correction.
- Leave `.copier-answers.yml` as it is. Copier owns `_commit`, and the next `copier update` writes the same template text.
- The change alters no behavior that a consumer observes, so it has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- Each instruction file of this repository gives the same 7 person steps and the same retry limit as the templates.

## Feasibility

- `diff templates/repository/openspec/config.yaml openspec/config.yaml` before the change showed the 2 differences above (checked on 2026-12-04 at main of dan-petty/github-workflows, release 0.8.13).
- `git grep -n -E "2 (failed )?retries|at most 2|2 times|2 more"` after the change prints nothing, with the archive of change 78 left out.

## Existing Tool Considered

Copier (MIT) renders the template files and a later `copier update` brings them. The change copies the merged text so that the update finds no conflict. It builds no code and deletes no internal code.
