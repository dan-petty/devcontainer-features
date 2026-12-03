# Proposal

## Why

Issue #45 reports that `devops openspec check` fails on main, because the root `package-lock.json` pins no `@fission-ai/openspec`, so no version writes the skills.

## What Changes

- Add `@fission-ai/openspec` at an exact version to the devDependencies of `package.json`.
- Refresh `package-lock.json` with `npm install --package-lock-only --ignore-scripts` so it holds the resolved entry of the package.
- Name the new pin in the `Dependencies` section of `CONTRIBUTING.md`, which lists the packages that Renovate updates.
- Add a spec delta in a new capability `openspec-tooling` that requires the pin and the lockfile entry, each proved by a command.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `openspec-tooling`: OpenSpec dev dependency, Lockfile in sync

### Modified Capabilities

None.

## Impact

- Code: `package.json`, `package-lock.json`, `CONTRIBUTING.md`

## Feasibility

- Premise confirmed from the inputs: `search_code` for `fission-ai` on the staged commit returned `No match.`, so no file of the commit names the package.
- The context shows `package-lock.json` with `"semver": "7.8.6"` and `"@devcontainers/cli": "0.91.0"` as the only devDependencies, and no `node_modules/@fission-ai/openspec` entry. `package.json` lists the same two exact pins.
- Probes: "The path `package-lock.json` is a file of the staging commit." and "The path `package.json` is a file of the staging commit."
- The probes did not check `semver` and `main` (bound of 10 commands reached). They are not checked and the plan does not rely on them.
- The exact version of `@fission-ai/openspec` is not checked in this run. The first check of the implementation is `npm view @fission-ai/openspec version`. It needs a network and the program `npm`, which the runner lists as an image tool.
- `npm install --package-lock-only --ignore-scripts` needs a checkout of the repository and a network to read the registry. The program `npm` is in the image (source: runner image tools). It runs no container engine, so the pod setting of a read-only root applies only if the checkout is writable.
- `uv run devops openspec check` needs a checkout of the repository with the new `package.json` and `package-lock.json`, and no network. The program `devops` is in the image. The runner also lists `openspec` as an image tool.
- Premise confirmed against the real system: at `devops-cli 0.272.0`, `devops openspec check` compares no version of the tool, so it passes with no pin. The missing pin is still the fault that the issue names: the tool docstring of `devops-cli` says a run in a checkout starts the `openspec` that `npm ci` links from `package-lock.json`, else the one on PATH. The pin fixes that version, so the change stands and both requirements hold.
- No constant of the staged tree is relied on.
- The open item search was not run for overlaps, and the context lists no overlap, no metric sender and no issue dependency.

## Existing Tool Considered

npm and `@fission-ai/openspec` (https://github.com/Fission-AI/OpenSpec, MIT, maintained) cover the need. The change builds no code. Renovate updates the pin, as `CONTRIBUTING.md` says it does for the other two pins.

## Dependencies

None.
