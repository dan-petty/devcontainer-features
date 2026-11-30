# Design

## Decisions

- **Two shards of `test-scenarios`.** The scenario step is 96% of the time of the job that sets the run time. A second matrix leg divides that step. No other job changes.
- **Edit `scenarios.json` in the job.** The job edits this file now to set the base image. A second `jq` filter keeps the scenarios of the shard, and the CLI runs the file as it is.
- **Groups of equal `features`.** Most of the time of a scenario is the build of its container. The filter groups the scenarios that have equal `features` and gives each second group to a shard, so these scenarios can use the same layers of the build cache.
- **No list of scenario names.** `range($shard; length; $shards | length)` over the groups puts each group in one shard. A new scenario needs no edit of the workflow.
- **The log names the scenarios.** The step prints the scenarios of its shard.
- **A shard can be empty.** A Feature whose scenarios have equal `features` gives an empty file to shard 1. The CLI then ends with the exit code 0, and shard 0 runs each scenario.
- **The step of the dockerCompat skip line does not change.** It reads the edited file, so it runs in the shard that has `with_docker_in_docker`.
- **One list of the shards.** The output `shards` of `detect-changes` gives the matrix values, and the step reads the same list for the number of shards. With the number in a second place, an edit of one place could leave some scenarios out while the check passes. A matrix cannot read the `env` context, and an expression cannot give the length of a matrix value. The list holds the numbers from 0 with no gap.

## Estimate

The model takes the time of each scenario from the job logs of the four runs. A shard job takes the other time of its measured job and the times of its scenarios. A scenario that loses a cached build adds the time of that build. Each shard job starts when its measured job started. The model adds 7 s for the job `Feature tests`.

| Run | Measured | Two shards | Three shards |
| :--- | ---: | ---: | ---: |
| 45090000034 | 460 s | 286 s | 253 s |
| 45091013216 | 452 s | 276 s | 205 s |
| 45091808946 | 500 s | 387 s | 351 s |
| 46477632652 | 355 s | 222 s | 191 s |
| Mean | 442 s | 293 s | 250 s |

- With two shards, the longest estimated shard job is 310 s.
- In run 45091808946, the job that ends last waited 65 s for a runner.
- The estimated added runner time of a run is 130 s with two shards and 244 s with three.

## Rejected alternatives

- **Run the scenarios of one job at the same time.** The CLI 0.91.0 removes each container with the label `devcontainer.is_test_run=true` at the end of a run, so one process removes the containers of another. The option `--preserve-test-containers` stops that, but the scenarios of `podman-outside-podman` also use the same host engines, and the job then needs copies of the project and one log for each process.
- **One job for each scenario.** A run of two Features and three images would have 54 jobs in place of 6, and each job would build with an empty cache.
- **Give each second scenario, or each half of the file, to a shard.** The same model gives a mean of 350 s and 337 s, and 500 s and 389 s of added runner time, because scenarios lose cached builds. The mean leaves little room below 360 s.
- **Three shards.** It adds six more jobs than two shards. Two shards meet the target in the model. Use three when the mean of new runs is more than 6 minutes.
- **A list of scenario names for each shard.** A new scenario that no list names would not run.
- **Keep the build cache between runs.** `devcontainer features test` of the CLI 0.91.0 has no option for a cache source. The Features pin no package version, so a kept layer would also hide a change of the package archive.
- **Remove a scenario, a base image or a Feature of a scenario.** The run would test less.

## Risks

- The estimate is not a measurement. A runner can be slower than in the four runs, and a job can wait for a runner.
- A full run has six more jobs. The jobs of this repository that ran at one time reached 24 in the time of run 46477632652. With a lower limit of jobs, some jobs wait.
- A scenario that needs the state of an earlier scenario fails when it moves to the other shard or to another place in the order. Each test script now creates the data that it reads.
- A new scenario can move other scenarios to the other shard, and can make one shard much longer than the other.

## Security

The change adds no action, no permission and no secret. The new step gets the Feature id and the shard in environment variables, and no value of the pull request goes into the text of the script.
