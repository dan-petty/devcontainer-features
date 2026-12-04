# Tasks

## 1. Give the project steps to agents

Kind: documents.

- [x] 1.1 Replace the merge sentence of `AGENTS.md` with the sentence of the template
  - Verification: `$ git grep -n "Only a person merges pull requests, sees a secret value or works on hardware" AGENTS.md` prints one line
- [x] 1.2 Replace `openspec/config.yaml` with the template file
  - Verification: `$ git grep -n -i -E "manual check|a person writes|only a person can run" openspec/config.yaml` prints nothing
- [x] 1.3 Give the reason and the agent check for the package visibility in the section Release of `CONTRIBUTING.md`
  - Verification: `$ git grep -n "no API of GitHub sets the visibility" CONTRIBUTING.md` prints one line

## 2. Name no person as the runner in the spec

Kind: documents.

- [x] 2.1 Change the two scenarios of `openspec-tooling` to state the command with no actor
  - Verification: `$ git grep -n "A person runs" -- openspec/specs` prints nothing
