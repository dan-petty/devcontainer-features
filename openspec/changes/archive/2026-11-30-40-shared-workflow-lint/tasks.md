# Tasks

## 1. Run the shared lint in the lint check

Kind: other (workflow).

- [x] 1.1 In `.github/workflows/lint.yaml`, add the job `workflows` that calls `lint.yml` of dan-petty/github-workflows at the commit of `v0.3.2`. Make `lint` need it, run with `if: always()` and read its result with `re-actors/alls-green` as the first step. Delete the `shellcheck` step. Read the checks on a pull request: `Workflows / Lint` and `lint` pass, and a tracked `*.sh` file with a `shellcheck` error makes the two fail.
  - Verification: `$ actionlint .github/workflows/lint.yaml`
- [x] 1.2 Check the permissions and the pins of the two jobs.
  - Verification: `$ zizmor --offline .github/`
- [x] 1.3 Check that the shell scripts pass the command of the shared lint at its `shellcheck` version.
  - Verification: `$ git ls-files -z '*.sh' | xargs -0 -r shellcheck`

## 2. Describe the shared lint

Kind: other (documents).

- [x] 2.1 In `CONTRIBUTING.md`, say what `Workflows / Lint` and `lint` check, how to run the three linters and at which versions, which runner the shared job uses, and that Renovate updates the pin. Compare the text with `.github/workflows/lint.yaml` and with `lint.yml` at the pinned commit.
