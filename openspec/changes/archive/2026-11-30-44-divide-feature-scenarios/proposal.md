# Proposal

## Why

The target of a CI check is 5 minutes, with a tolerance of 1 minute. A run of `.github/workflows/test-pr.yaml` that tests each Feature takes more: the mean of four runs is 442 seconds (#44). The Dev Containers CLI runs the scenarios of a Feature one after the other, and one job of `test-scenarios` runs the nine scenarios of its Feature. In each of the four runs, the last test job to end is a job of `test-scenarios`.

## What Changes

- Add the output `shards`, the list of the shards 0 and 1, to the job `detect-changes`.
- Add the matrix value `shard` from this output to the job `test-scenarios`. The job has two matrix legs for each Feature and base image.
- Add a step that keeps the scenarios of the shard in `scenarios.json` before the run. Scenarios with equal `features` stay in one shard.
- Say in `CONTRIBUTING.md` how the job divides the scenarios, that each scenario must pass alone, and how to change the number of shards.
- Keep each scenario, each base image, each test script, each other job and the check name `Feature tests`.
- The change fits one pull request. It has no spec delta (`skip_specs: true`): it changes a CI workflow and a document, and no behavior that a user of a Feature observes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- CI: a run that tests two Features has 27 jobs, not 21. Each added job does its own checkout, `npm ci` and, for `podman-outside-podman`, start of the Podman services.
- The names of the jobs of `test-scenarios` end with the shard, for example `test-scenarios (podman-in-podman, debian:sid, 0)`. No required check names them.
- Files: `.github/workflows/test-pr.yaml`, `CONTRIBUTING.md`.

## Feasibility

Measured on the runs 45090000034, 45091013216, 45091808946 and 46477632652 of `test-pr.yaml`, from the times of their jobs and steps and from their job logs. The run time is from the first job start to the last job end.

| Measure | Value |
| :--- | :--- |
| Run time | 460, 452, 500 and 355 s, mean 442 s |
| A `test-scenarios` job (24 jobs) | 207 to 445 s |
| Its step that runs the scenarios | 201 to 430 s, 96% of the job time |
| Its other steps | 5 to 28 s |
| A `test` job and a `podman-host` job | 34 to 67 s and 54 to 97 s |
| `test-global` (one run) | 165 s |
| Time of the scenarios: build of the container, start, tests | 85%, 4.5%, 10.5% |

- A scenario that builds image layers that an earlier scenario of the same job built takes them from the Docker build cache. For example, in the job `podman-outside-podman` on `debian:sid` of run 46477632652, the build and the start of `rootful_proxy` took 3 s, and those of `foreign_uid_proxy`, which has other options, took 51 s.
- The source of `@devcontainers/cli` 0.91.0 runs the entries of `scenarios.json` in a loop, one after the other. Its option `--filter` takes one string and keeps the scenarios whose name contains it.
- The same CLI on a computer, with a `docker` command that does nothing: a `scenarios.json` of `{}` ends with the exit code 0, and a file of one shard starts with the first scenario of that file.

The estimate of the run time with two shards is in `design.md`. It is a model of the four runs, not a new run.

## Existing Tool Considered

The matrix of GitHub Actions gives the jobs, and `jq`, which the job uses now, divides the file. The option `--filter` of the Dev Containers CLI cannot name a set of scenarios. The change adds no tool and deletes no internal code.
