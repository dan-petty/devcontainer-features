# Tasks

## 1. Report one result of the tests

Kind: other (workflow).

- [x] 1.1 Add the job `feature-tests` to `.github/workflows/test-pr.yaml` with the name `Feature tests`, `needs` of each other job, `if: always()`, `permissions: {}`, `timeout-minutes: 5` and the pinned `re-actors/alls-green` step. Read the check on a pull request: it succeeds when each test job succeeds or is skipped, and it fails when one test job fails.
  - Verification: `$ actionlint .github/workflows/test-pr.yaml`
- [x] 1.2 Check the permissions and the pin of the new job.
  - Verification: `$ zizmor --offline .github/workflows/`

## 2. Declare the required checks

Kind: other (settings).

- [x] 2.1 Run `uvx copier@9.19.1 update --vcs-ref=:current: --data required_checks='Feature tests,lint,validate' --skip-answered --defaults`.
  - Verification: `$ uvx check-jsonschema --schemafile https://raw.githubusercontent.com/dan-petty/github-workflows/v0.2.0/templates/github-repository.schema.json github/repository.yaml`

## 3. Document the check

Kind: other (documents).

- [x] 3.1 In `CONTRIBUTING.md`, say what `Feature tests` reports, which checks `github/repository.yaml` declares, and where a new test job goes. Compare the paragraph and the Workflows table with the jobs of `.github/workflows/test-pr.yaml`.

## Workflow follow-up

- Pending a person: after the merge, give each open pull request a new head. Then, in the ruleset `main`, replace the required checks `detect-changes`, `test`, `test-scenarios` and `podman-host` with `Feature tests`.
- Pending a person: after that change, open a draft pull request that changes one Feature, and read that each required check reports.
