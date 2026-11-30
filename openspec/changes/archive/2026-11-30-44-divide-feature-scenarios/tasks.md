# Tasks

## 1. Divide the scenarios of each Feature between two jobs

Kind: other (workflow).

- [x] 1.1 Add the output `shards` to the job `detect-changes`, and add the matrix value `shard` and the step that keeps the scenarios of the shard to the job `test-scenarios` of `.github/workflows/test-pr.yaml`. Repeatable check on a pull request that changes a file of the test tooling: `test-scenarios` reports two legs for each Feature and base image, the legs of one Feature and image name each scenario once, and `Feature tests` reports the result.
  - Verification: `$ actionlint .github/workflows/test-pr.yaml`
- [x] 1.2 Check that the filter of the step puts each scenario of each Feature in one shard. The command prints `true` for each file.
  - Verification: `$ for f in test/podman-*/scenarios.json; do jq -e --argjson shards '[0, 1]' '. as $all | [$shards[] as $shard | to_entries | group_by(.value.features) | .[range($shard; length; $shards | length)][] | .key] | sort == ($all | keys)' "$f" || exit 1; done`
- [x] 1.3 Check the permissions, the pins and the shell input of the workflow.
  - Verification: `$ zizmor --offline .github/workflows/`

## 2. Document the shards

Kind: other (documents).

- [x] 2.1 In `CONTRIBUTING.md`, say how `test-scenarios` divides the scenarios, that each scenario must pass alone, and how to change the number of shards. Compare the text with the job.
  - Verification: `$ grep -n -i shard CONTRIBUTING.md .github/workflows/test-pr.yaml`
