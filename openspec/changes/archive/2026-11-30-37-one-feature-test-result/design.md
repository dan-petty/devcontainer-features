# Design

## Decisions

- **One result job with `re-actors/alls-green`.** The check name `Feature tests` does not change with the Features or the images of the matrix, so a ruleset can require it.
- **`if: always()`.** The job must also report after a failed or cancelled job. A skipped required check passes.
- **`allowed-skips` names each job except `detect-changes`.** `test`, `test-scenarios`, `podman-host` and `test-global` have a condition that skips them when the changed files select no test. `detect-changes` has no condition, and a failure of it skips the other jobs, so it must succeed.
- **Cover `test-global`.** The job tests the Features together. The result covers each test job of the workflow.
- **`permissions: {}` and no checkout.** The action reads only the `needs` context.
- **Declare the end state in `github/repository.yaml`.** The file names the checks that the ruleset requires after the step of a person. `CodeQL` and `Analyze (actions)` stay in the live ruleset and are not part of the answer.

## Rejected alternatives

- **Require the names of the matrix legs.** A name holds the Feature id and the image. A pull request that changes no Feature reports only the bare names, so no fixed list of names fits each pull request.
- **Require only `lint`, `validate` and the title check.** A failed Feature test would then not block a merge.
- **A shell step that reads `needs.*.result`.** It is code that this repository must keep and test. `re-actors/alls-green` does the same work.
- **`if: ${{ !cancelled() }}`.** GitHub skips the job in a cancelled run, and a skipped required check passes.
- **Remove the path filter and run each test on each pull request.** Each pull request would run the full matrix, and the matrix legs would still have no fixed name.

## Risks

- A new push cancels the run of the previous push, and `Feature tests` of that run fails. GitHub requires the checks of the present head, so the result of the previous head does not block.
- An open pull request reports `Feature tests` only after it gets a new head. For this reason, the ruleset step comes after that.

## Security

The job runs no code of the pull request, checks out nothing, and gets a token with no permission. The action is pinned to a full commit SHA.
