# openspec-tooling Specification

## Purpose

Defines how the repository pins the OpenSpec command line tool in its npm manifests, so that the OpenSpec check of the devops command passes on the default branch.

## Requirements

### Requirement: OpenSpec dev dependency
The root `package.json` MUST list `@fission-ai/openspec` in devDependencies at an exact version.

#### Scenario: The check finds the pin
- **WHEN** A person runs `uv run devops openspec check` at the root of the branch.
- **THEN** The command exits 0 and prints no finding that asks to add `@fission-ai/openspec` to the devDependencies.

### Requirement: Lockfile in sync
The root `package-lock.json` MUST hold the resolved entry of `@fission-ai/openspec`, so the lockfile agrees with `package.json`.

#### Scenario: The lockfile needs no further change
- **WHEN** A person runs `npm install --package-lock-only --ignore-scripts` at the root of the branch, and then `git diff --exit-code -- package-lock.json`.
- **THEN** The `git diff` command exits 0 and prints no diff.
