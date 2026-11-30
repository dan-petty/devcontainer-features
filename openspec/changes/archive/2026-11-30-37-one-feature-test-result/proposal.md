# Proposal

## Why

The ruleset `main` requires the checks `test`, `test-scenarios` and `podman-host`. These are matrix jobs of `.github/workflows/test-pr.yaml`. A matrix job that runs reports `<job> (<feature>, <image>)` and no check with the bare job name, so a pull request that selects a Feature to test waits with no end (#37). The workflow needs one check with a fixed name that gives the result of the tests.

## What Changes

- Add the job `feature-tests` (check name `Feature tests`) to `.github/workflows/test-pr.yaml`. It needs `detect-changes`, `test`, `test-scenarios`, `podman-host` and `test-global`, runs with `if: always()`, and asks `re-actors/alls-green` for one result. Each job except `detect-changes` can be skipped.
- Declare the required checks `Feature tests`, `lint` and `validate` with the Copier answer `required_checks`. Copier writes `.copier-answers.yml` and `github/repository.yaml`.
- Say in `CONTRIBUTING.md` what `Feature tests` reports and why a matrix job is not a required check.
- Keep the path filter, each job name and each file under `src/` and `test/`.
- The change fits one pull request. It has no spec delta (`skip_specs: true`): it changes a CI workflow, the declared repository settings and a document, and no behavior that a user of a Feature observes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- CI: each pull request reports the new check `Feature tests`. A failed global scenario (`test-global`) now fails this check; no required check covers that job today.
- Settings: the ruleset `main` changes only by the step of a person under "Workflow follow-up" in the tasks. Until that step, a pull request that selects a Feature still waits for `test`, `test-scenarios` and `podman-host`.
- Files: `.github/workflows/test-pr.yaml`, `.copier-answers.yml`, `github/repository.yaml`, `CONTRIBUTING.md`.

## Feasibility

- `GET /repos/dan-petty/devcontainer-features/rulesets/27642978` lists the required contexts `detect-changes`, `test`, `test-scenarios`, `podman-host`, `lint`, `validate`, `PR title / Semantic PR title`, `CodeQL` and `Analyze (actions)`.
- The check runs of the head of #10, which changed `src/` and `test/`, hold `test (podman-outside-podman, debian:sid)` and the other matrix legs, and no run `test`, `test-scenarios` or `podman-host`.
- The check runs of the head of #35, which changed no Feature, hold `test`, `test-scenarios`, `podman-host` and `test-global` with the conclusion `skipped`.
- The tag `v1.3.0` of `re-actors/alls-green` points to the commit `b5b5b37504aa4183270bd3d855c52a67f212be35`. At that commit, `action.yml` takes the inputs `jobs` and `allowed-skips`.
- [GitHub documents](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks) that a job that a condition skips reports success. Thus the result job must run with `always()`.
- `uvx copier@9.19.1 update --vcs-ref=:current:` with the new answer keeps the template at `v0.2.0` and changes only `.copier-answers.yml` and `github/repository.yaml`.

## Existing Tool Considered

`re-actors/alls-green` v1.3.0 (BSD-3-Clause, maintained) gives one result from the `needs` context. The change uses it and adds no tool code. It deletes no internal code.
