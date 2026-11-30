# Design

## Decisions

- **A second use of the existing filter step.** The filter `tooling` names the files that decide how a test runs: the files of the CLI version, the script that starts the Podman services of the runner, and the workflow itself.
- **A tooling change selects each Feature.** The step `ids` replaces the list of changed files with the tracked files `src/<id>/devcontainer-feature.json`. The existing code then reads each id and checks it, so a new Feature needs no edit.
- **A failed list stops the step.** `git ls-files` has its own assignment, so `errexit` stops the step when the command fails. An empty list from a failed command would skip each Feature test, and `Feature tests` would succeed.
- **The output `global` is true for a tooling change.** The condition of `test-global` does not change.
- **`feature-tests` does not change.** Its `needs` and `allowed-skips` already name each test job. Only its comment changes.
- **Name each tooling file.** A new script that a test job uses goes in the filter. `CONTRIBUTING.md` says so.

## Rejected alternatives

- **Add the tooling paths to the filter `features`.** The script reads the second part of each path as a Feature id. `.github/scripts/start-podman-host.sh` gives `scripts` and `package.json` gives no id, so no Feature is selected.
- **Match only a change of the CLI version in `package.json` or `package-lock.json`.** `dorny/paths-filter` matches paths, not the content of a file. This needs more shell code. The other dependency in these files is `semver`, and its update costs one run of the tests.
- **Remove the path filter and run each test on each pull request.** A pull request that changes only a document would run the full matrix.
- **Call `test-all.yaml` for a tooling change.** It tests on `debian:sid` only, it has no `podman-host` job, and `Feature tests` does not read its result.
- **Turn off the automerge of the CLI update.** A person would merge the update, and no test would run with the new CLI.

## Risks

- The Features pin no package version. A change in the Debian or Ubuntu archive can fail a leg of a pull request that changes only the tooling. `test-all.yaml` tests each week on `debian:sid` only, so a failure on `debian:trixie` or `ubuntu:noble` can show first on such a pull request.
- A test file that the filter does not name gets no test.

## Security

The change adds no action, no permission and no secret. No file name of the pull request goes into the text of a script: the step passes the filter results in environment variables. The list of Features of a tooling change comes from the tracked files of the checkout, and the step uses an id only when its `devcontainer-feature.json` exists, as before.
