# Proposal

## Why

The path filter of `.github/workflows/test-pr.yaml` selects a test only for a file under `src/` or `test/`. A pull request that changes only the test tooling runs no Feature test and no global scenario, and the required check `Feature tests` accepts the skipped jobs (#41). Thus Renovate can merge an update of the locked Dev Containers CLI before a test runs with it.

## What Changes

- Add the filter `tooling` to the `dorny/paths-filter` step of the job `detect-changes`. It names `package.json`, `package-lock.json`, `.github/scripts/start-podman-host.sh` and `.github/workflows/test-pr.yaml`.
- When the filter matches, select each Feature of `src/` for the jobs `test`, `test-scenarios` and `podman-host`, and run the job `test-global`.
- Say in `CONTRIBUTING.md` which files are the test tooling and which tests a change to them runs.
- Give one rule for a new test job of `test-pr.yaml` in the comment above the job `feature-tests` and in `CONTRIBUTING.md` (#39): the job goes in `needs`, and in `allowed-skips` when GitHub can skip it.
- Keep each job name, each check name, each file under `src/` and `test/`, and the tests that a change to other files selects.
- The change fits one pull request. It has no spec delta (`skip_specs: true`): it changes a CI workflow and a document, and no behavior that a user of a Feature observes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- CI: a pull request that changes a file of the test tooling runs three jobs for each Feature and base image, and `test-global`. With two Features and three images, these are 18 matrix legs and one more job. The legs run in parallel. In the run of the test workflow of 2026-11-23 that tested the two Features, the longest of the 18 legs took 445 seconds.
- Renovate: an update of the Dev Containers CLI or of `semver`, a lock file maintenance and an update of an action of `test-pr.yaml` each run these tests. A failed test stops the merge.
- Files: `.github/workflows/test-pr.yaml`, `CONTRIBUTING.md`.

## Feasibility

- At commit d33018c, `test-pr.yaml` holds the filters `features` (`src/**`, `test/**`) and `global` (`test/_global/**`).
- #16 changed only `package.json` and `package-lock.json` (`@devcontainers/cli` 0.91.0). The check runs of its head 9231d323 hold `test`, `test-scenarios` and `podman-host` with the conclusion `skipped`.
- `.github/renovate.json` extends the preset `github>dan-petty/infra//renovate/base`, which sets `automerge: true`.
- `GET /repos/dan-petty/devcontainer-features/rulesets/27642978` lists the required contexts `Analyze (actions)`, `CodeQL`, `PR title / Semantic PR title`, `lint`, `validate` and `Feature tests`. No required context names a test job, so a pull request that runs the matrix can merge.
- `dorny/paths-filter` at `ceb8a2b8f2d89434be7ff52d3de7ec3738c5cc9d` (v4.0.3), run on a computer on a commit that changes only `package-lock.json`: with the workflow of d33018c, no filter matches, the step `ids` does not run and `test-global` does not run. With this change, `tooling` matches, the script of the step `ids` gives `["podman-in-podman","podman-outside-podman"]` and the condition of `test-global` is true. A commit that changes only `src/podman-in-podman/NOTES.md` gives `["podman-in-podman"]` with the two workflows.

## Existing Tool Considered

`dorny/paths-filter` v4.0.3 (MIT, maintained), which the job uses now, gives the filter. `git ls-files` lists the Features. The change adds no tool and no tool code. It deletes no internal code.
