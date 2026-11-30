# Design

## Decisions

- **Pin the commit of `v0.3.2`, with the tag in a comment.** Renovate reads this form and updates both.
- **Give no input `runs-on`.** The job of the shared workflow then runs on `ubuntu-26.04`. This repository selects no other runner.
- **State `contents: read` on the job `workflows`.** A called workflow cannot raise the permissions of its caller, and the shared job asks for this grant.
- **The required check `lint` carries the result.** `lint` needs `workflows` and reads its result with `re-actors/alls-green`, which `test-pr.yaml` also uses. No ruleset step is necessary.
- **`if: always()`.** `lint` must also report after a failed or cancelled shared lint. GitHub reports success for a required check of a job that a condition skips.
- **The result step comes first.** The job stops before the checkout when the shared lint does not succeed.

## Rejected alternatives

- **Pin `v0.3.0`, the first release that holds `lint.yml`.** Its job reads a mise config file of the caller, so such a file can change the result of the lint (dan-petty/github-workflows#33). `v0.3.2` corrects this.
- **Require `Workflows / Lint` in the ruleset.** A person must then change the ruleset, and the Copier answer `required_checks` must change. `lint` is required now.
- **`needs` with no `if`.** GitHub skips `lint` when `workflows` fails, and a skipped required check passes.
- **`if: ${{ !cancelled() }}`.** GitHub skips the job in a cancelled run, and a skipped required check passes.
- **A shell step that reads `needs.workflows.result`.** It is code that this repository must keep. `re-actors/alls-green` does the same work.
- **Keep the `shellcheck` step.** It runs the command of the shared lint on the same files with a second version, and the two results can differ.

## Risks

- When the shared lint fails, `lint` runs no other check. A second fault shows only on a later head.
- A new release of the shared workflow can add a finding. Its pin comes in a pull request, and that pull request then fails `lint`.

## Security

The called workflow is pinned to a full commit SHA. Its job gets `contents: read` and no secret.
