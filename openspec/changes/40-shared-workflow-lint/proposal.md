# Proposal

## Why

The job `lint` of `.github/workflows/lint.yaml` runs the `shellcheck` of the runner image on the shell scripts. No workflow of this repository runs `actionlint` or `zizmor` on the workflow files. dan-petty/github-workflows has a reusable workflow that runs the three linters at locked versions (#40).

## What Changes

- Add the job `workflows` (name `Workflows`) to `.github/workflows/lint.yaml`. It calls `.github/workflows/lint.yml` of dan-petty/github-workflows at the commit of the release `v0.3.2` with `contents: read`. Its check is `Workflows / Lint`.
- Make the job `lint` need `workflows` and run with `if: always()`. Its first step asks `re-actors/alls-green` for the result of `workflows`, so `lint` fails when the shared lint does not succeed.
- Delete the `shellcheck` step of `lint`. The shared lint runs `shellcheck` on the same files. Keep each other step.
- Describe the shared lint, its local commands and its runner in `CONTRIBUTING.md`.
- The change fits one pull request. It has no spec delta (`skip_specs: true`): it changes a CI workflow and a document, and no behavior that a user of a Feature observes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- CI: each run of `Lint` reports the new check `Workflows / Lint`. The check `lint` keeps its name and starts after the shared lint. A finding of `actionlint` or `zizmor` now makes `lint` fail.
- Tools: `shellcheck` comes from the pinned release of the shared workflow, not from the runner image.
- Settings: the ruleset `main` and `github/repository.yaml` do not change. The required check `lint` gives the result of the shared lint.
- Files: `.github/workflows/lint.yaml`, `CONTRIBUTING.md`.

## Feasibility

Checked on 2026-11-30 against the commit `d33018c` of this repository.

- `v0.3.0` is the first release of dan-petty/github-workflows that holds `.github/workflows/lint.yml`: `v0.2.0` does not hold it. The latest release is `v0.3.2`, and its tag points to the commit `c1a7286ac879cc7aadba76654037b1a5fe9e0712`. Its release notes name one change, the correction of dan-petty/github-workflows#33 in `lint.yml`. Its `mise.toml` and `mise.lock` are those of `v0.3.0`.
- At that commit, `lint.yml` is a `workflow_call` workflow. Its job `Lint` takes `contents: read` and runs `actionlint`, `shellcheck` on each tracked `*.sh` file and `zizmor --offline .github/`.
- `mise install --locked` with the `mise.toml` and `mise.lock` of that commit installs `actionlint` 1.7.12, `shellcheck` 0.11.0 and `zizmor` 1.33.1. The three commands of the job pass on this repository before and after the change.
- With the same `shellcheck` command, a tracked scratch script with an unquoted variable ends with exit code 123.
- `src/normalize_needed_jobs_status.py` of `re-actors/alls-green` at `b5b5b37504aa4183270bd3d855c52a67f212be35`, run offline with no allowed skip, ends with exit code 0 for the result `success` and 1 for `failure`, `cancelled` and `skipped`.
- `GET /repos/dan-petty/devcontainer-features/rulesets/27642978` requires the context `lint` and no context `Workflows / Lint`.
- A local run of Renovate 45.6.2 reads the new pin as the dependency `dan-petty/github-workflows` of type `workflow` at `v0.3.2`. The preset `github>dan-petty/infra//renovate/base` turns off the updates of this library only in `pr-title.yml` and `release.yml`.

## Existing Tool Considered

The reusable workflow `lint.yml` of dan-petty/github-workflows covers the need, and `re-actors/alls-green` v1.3.0 gives its result to `lint`. The change builds no tool code. It deletes the `shellcheck` step of `lint.yaml`.
