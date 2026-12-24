# Proposal: #137

## Why

The spec `openspec-tooling` proves the pin of OpenSpec with `devops openspec check` (#137). The `devops` command has no such subcommand, so nobody can run the scenario. `CONTRIBUTING.md` names the same command in "Set up".

## What Changes

- The scenario of the requirement "OpenSpec dev dependency" reads the pin with `npm pkg get` and expects one exact version. The requirement keeps its text.
- `CONTRIBUTING.md` says that `npm ci` gives `devops openspec` the pinned OpenSpec CLI.
- The change fits one pull request.

## Capabilities

Modified: `openspec-tooling` (the proof of one requirement; no behavior changes).

## Impact

- A person or an agent can run the scenario with npm alone, before `npm ci` and with no network.

## Feasibility

- `devops openspec check` of devops-cli 0.423.5 exits with "No such command 'check'". ADR 0062 of dan-petty/devops-cli records that the command left in dan-petty/devops-cli#8042.
- `npm pkg get "devDependencies.@fission-ai/openspec"` prints `2.4.2` with npm 12.2.3 and `"2.4.2"` with npm 10 and npm 11. With no such dependency, npm 12 prints nothing and the older versions print `{}`.
- `devops openspec` starts `node_modules/.bin/openspec` of the checkout when `npm ci` installed it (`src/devops_cli/openspec/tool.py` of dan-petty/devops-cli).

## Existing Tool Considered

`npm pkg get` of npm (Artistic-2.0) reads the field. The change builds no code and deletes no internal code.
