# Tasks

## 1. Divide the scenarios of the full tests between jobs

Kind: other (workflow and a refactor that keeps behavior).

- [x] 1.1 Move the filter and the list of the shards from `.github/workflows/test-pr.yaml` to `.github/scripts/scenario-shards.sh`, call the script from `test-pr.yaml`, and add the script to the filter `tooling`. The command prints `true` for each file: the shards of the script put each scenario in one shard.
  - Verification: `$ d=$(mktemp -d) && list=$(.github/scripts/scenario-shards.sh list) && shards=$(jq -r '.[]' <<< "${list#shards=}") && for s in $shards; do mkdir "$d/$s" && cp -r .github test "$d/$s/" && for id in podman-in-podman podman-outside-podman; do (cd "$d/$s" && .github/scripts/scenario-shards.sh keep "$id" "$s") || exit 1; done; done && for id in podman-in-podman podman-outside-podman; do f=test/$id/scenarios.json; jq -es '.[0] as $all | .[1:] | (add == $all) and ((map(length) | add) == ($all | length))' "$f" "$d"/*/"$f" || exit 1; done && rm -r "$d"`
- [x] 1.2 Add the job `test-scenarios` to `.github/workflows/test-all.yaml`, and run its job `test` with `--skip-scenarios`. Repeatable check on a run of the workflow: `test-scenarios` reports two legs for each Feature, the two legs of a Feature name each scenario once, and the job `test` runs no scenario.
  - Verification: `$ actionlint .github/workflows/test-all.yaml .github/workflows/test-pr.yaml`
- [x] 1.3 Check the permissions, the pins and the shell input of the workflows, and check the script.
  - Verification: `$ zizmor --offline .github/ && shellcheck .github/scripts/scenario-shards.sh`

## 2. Document the shards

Kind: other (documents).

- [x] 2.1 In `CONTRIBUTING.md`, name the jobs that divide the scenarios, the file of the list of the shards, the files of the test tooling and the tests of `test-all.yaml`. Compare the text with the workflows and the script.
  - Verification: `$ grep -n -i shard CONTRIBUTING.md .github/workflows/test-all.yaml .github/workflows/test-pr.yaml .github/scripts/scenario-shards.sh`

## Workflow follow-up

- Pending a person: after the merge, check the run time of the next runs of `test-all.yaml` on `main`. The mean is 360 seconds or less.
