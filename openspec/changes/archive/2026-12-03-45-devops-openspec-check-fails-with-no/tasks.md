# Tasks

## 1. Pin OpenSpec in package.json and the lockfile

Kind: other. Reads: `package.json`, `package-lock.json`, `CONTRIBUTING.md`. Changes: `package.json`, `package-lock.json`, `CONTRIBUTING.md`.

- [x] 1.1 Run `npm view @fission-ai/openspec version` to get the latest version. Add `@fission-ai/openspec` at that exact version to the devDependencies of `package.json`, in sorted order. Run `npm install --package-lock-only --ignore-scripts` to write the entry in `package-lock.json`. Run it a second time and confirm `git diff` shows no further change in `package-lock.json`
  - Verification: `$ uv run devops openspec check` passes
