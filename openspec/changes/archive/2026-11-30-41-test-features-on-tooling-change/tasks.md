# Tasks

## 1. Test each Feature when the test tooling changes

Kind: other (workflow).

- [x] 1.1 Add the filter `tooling` to `.github/workflows/test-pr.yaml`. When it matches, the step `ids` selects each Feature of `src/` and the output `global` is true. Repeatable check on a pull request that changes a file of the filter: `test`, `test-scenarios` and `podman-host` report one leg for each Feature and base image, `test-global` runs, and `Feature tests` reports the result.
  - Verification: `$ actionlint .github/workflows/test-pr.yaml`
- [x] 1.2 Check the permissions, the pins and the shell input of the workflow.
  - Verification: `$ zizmor --offline .github/workflows/`

## 2. Document the test tooling and the rule for a new test job

Kind: other (documents).

- [x] 2.1 In `CONTRIBUTING.md`, name the files of the test tooling and the tests that a change to them runs. Compare the list with the filter `tooling`.
  - Verification: `$ grep -n tooling CONTRIBUTING.md .github/workflows/test-pr.yaml`
- [x] 2.2 Give one rule for a new test job in the comment above the job `feature-tests` and in `CONTRIBUTING.md`.
  - Verification: `$ grep -n "GitHub can skip" CONTRIBUTING.md .github/workflows/test-pr.yaml`
