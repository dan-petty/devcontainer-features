# Design

## Decisions

- **The same two shards as `test-pr.yaml`.** The scenarios take most of the time of the job `test`. The groups of scenarios, the empty shard and the order of the groups do not change (#44).
- **One script for the filter and the list.** `scenario-shards.sh list` prints the line `shards=[0, 1]`. A step of the job `detect-changes` and a step of the job `features` write it to `GITHUB_OUTPUT`, and each matrix reads that output. `scenario-shards.sh keep <id> <shard>` keeps the scenarios of one shard. A matrix gets a computed value from an earlier job, and it cannot read the `env` context.
- **A failed script stops the run.** The script sets `errexit`, `nounset` and `pipefail`. When `list` or `keep` fails, its job fails, and `Feature tests` then fails on a pull request. An unknown argument ends with the exit code 2.
- **A second job definition in `test-all.yaml`.** It has the checkout, `npm ci`, the shard step, the start of the Podman services and the run of the scenarios. It has no step that changes the base image, because `scenarios.json` names `debian:sid`. It does not read the `dockerCompat` skip line, which `test-all.yaml` did not read before.
- **The job `test` keeps the duplicate test.** `--skip-scenarios` leaves the generated test and the duplicate test, both on `debian:sid`. The CLI skips the duplicate test of a Feature that has no `duplicate.sh`. No Feature has this file.
- **No lower time limit.** The time limits of the job `test` do not change.

## Estimate

The model reads the job log of each job `test` of a run. It takes the time of the build and run of the generated test, the time of each scenario, the time after the last scenario and the other time of the job. The new job `test` takes all of these times but the scenarios. A shard job takes the other time, the time after the last scenario and the times of its scenarios. The upper value adds the build time of the generated test once to each shard job, for a build cache that the shard no longer has. Each new job starts when the measured job `test` of its Feature started.

| Run | Measured | Two shards |
| :--- | ---: | ---: |
| 45940113957 | 409 s | 217 to 241 s |
| 45996057229 | 365 s | 209 to 232 s |
| 46047447168 | 355 s | 187 to 230 s |
| 46092621516 | 354 s | 166 to 206 s |
| 46118091159 | 402 s | 232 to 258 s |
| 46359319627 | 387 s | 224 to 248 s |
| 46468805962 | 363 s | 207 to 230 s |
| 46476650348 | 356 s | 202 to 230 s |
| 46480078627 | 367 s | 189 to 238 s |
| 46484901394 | 413 s | 266 to 287 s |
| 46499412988 | 362 s | 204 to 229 s |
| 46506621664 | 528 s | 354 to 398 s |
| 46506731298 | 354 s | 188 to 236 s |
| Mean | 386 s | 219 to 251 s |

- For the ten runs of #48, the mean is 210 to 240 s.
- The longest estimated shard job takes 248 s.
- In run 46506621664, a job waited 146 s for a runner. It is the one run with an estimate above 360 s.
- The estimated added runner time of a run is 52 to 187 s.

## Measurement

Two runs of `test-all.yaml` with the new jobs, started by hand (`workflow_dispatch`), ran on the branch of this change on 2026-11-30. Both runs passed.

| Run | Run time | Longest job | Runner time |
| :--- | ---: | ---: | ---: |
| 46513384731 | 281 s | 272 s | 970 s |
| 46514483862 | 226 s | 218 s | 926 s |

- Each run had eight jobs, and each job started 2 to 3 s after GitHub made it.
- For each Feature, the job `test` passed the generated test and skipped the duplicate test, and the two shards passed each of the nine scenarios one time.
- The ten runs of #48 used 834 s of runner time on average.

## Rejected alternatives

- **A reusable workflow for the job `test-scenarios`.** It gives one definition of the job. With the call `uses: ./.github/workflows/<file>`, `zizmor` 1.33.1 reports `self-repository` and ends with the exit code 12, so `Workflows / Lint` fails. With the call `uses: $/.github/workflows/<file>`, `actionlint` 1.7.12 reports that the value "is not following the format". These are the versions of the shared lint. A pass needs an ignore entry for one linter, which lowers a check. rhysd/actionlint#711 asks for the `$/` form. The repository dan-petty/github-workflows has such an entry for `zizmor` in its `.github/zizmor.yml`. Use a reusable workflow here when the two linters accept one form, or when the owner allows the entry.
- **A composite action for the shard step.** `zizmor` reports `self-repository` for `uses: ./<folder>`, and `actionlint` rejects `uses: $/<folder>` ("ref is missing").
- **A copy of the filter and of the list in `test-all.yaml`.** An edit of one list could leave scenarios out of one workflow while its check passes.
- **Split the scenarios from the job `test` with no shards.** The same model gives a mean of 347 to 377 s for the ten runs of #48.
- **Three shards.** It adds two more jobs to each full run. Two shards meet the target in the model.
- **Run the tests of `test-all.yaml` through `test-pr.yaml`.** `test-pr.yaml` also tests on `debian:trixie` and `ubuntu:noble` and under rootless Podman, so each push to `main` would run many more jobs.

## Risks

- The target is for the mean of the runs on `main`, and the measurement has two runs of one branch. A pull request does not start `test-all.yaml`.
- A full run has four more jobs. When the account has no free runner, more jobs can wait.
- A new scenario can move other scenarios to the other shard, and can make one shard much longer than the other.

## Security

The change adds no action, no permission and no secret. The new job has the permission `contents: read` of its workflow. The shard step gets the Feature id and the shard in environment variables, and no value goes into the text of a script.
