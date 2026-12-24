# Tasks

## 1. Name commands that exist

Kind: documents.

- [x] 1.1 Prove the pin with `npm pkg get` in the spec `openspec-tooling`
  - Verification: `$ npm pkg get "devDependencies.@fission-ai/openspec"` prints one exact version
- [x] 1.2 Name `devops openspec` in the section "Set up" of `CONTRIBUTING.md`
  - Verification: `$ git grep -n "devops openspec check" -- openspec/specs CONTRIBUTING.md` prints nothing
