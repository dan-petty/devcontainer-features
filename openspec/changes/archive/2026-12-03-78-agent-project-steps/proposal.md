# Proposal: #78

## Why

The owner decided on 2026-12-03 that an agent does each project management step that a command can do (#78). `AGENTS.md` says "Only a person merges pull requests." and `openspec/config.yaml` gives a person the first line of context and each check that "only a person can run". Both texts come from templates. `CONTRIBUTING.md` says "the owner makes each package public" with no reason, and the two scenarios of the spec `openspec-tooling` name "A person" as the runner of a command that any agent can run.

## What Changes

- Replace the sentence "Only a person merges pull requests." in `AGENTS.md` with the sentence of the template `AGENTS.md.j2` of dan-petty/devops-cli. A person keeps 7 steps: the merge outside homelab, a secret value, work on hardware, a release, the rotation of an exposed credential or of one that needs a provider login, a risk accepted past the 14-day limit, and any edit of `config.yaml`. An agent does each other step that a command can do, with a second agent that checks the result and at most 1 retry.
- Replace `openspec/config.yaml` with the file of `templates/repository/openspec/config.yaml` of dan-petty/github-workflows. An agent writes the first line of context from `README.md` and runs each check that a command can do. A person keeps only the 7 steps of the template.
- Both files are template-owned. A Copier update brings the same text later and finds no conflict.
- In the section Release of `CONTRIBUTING.md`, give the reason that a person makes each new package public: no API of GitHub sets the visibility of a package, so the step needs the login of a person. Add an agent check of the result: an anonymous read of the tag list returns `200`, with at most 1 more check, 1 hour later, after a `403`.
- In the spec `openspec-tooling`, drop "A person" as the runner in the two scenarios. The requirements keep their meaning.
- The change fits one pull request.

## Capabilities

Modified: `openspec-tooling` (wording of two scenarios; no behavior changes).

## Impact

- A later plan of this repository gives an agent each check that a command can do, with a verification command.

## Feasibility

- `curl` with an anonymous token from `https://ghcr.io/token?scope=repository:dan-petty/devcontainer-features/podman-in-podman:pull` reads `https://ghcr.io/v2/dan-petty/devcontainer-features/podman-in-podman/tags/list` with status `200` on 2026-12-03. The same request for a package that does not exist returns `403`.
- The REST API of packages (docs.github.com/en/rest/packages/packages) lists, reads and deletes packages. It has no endpoint that sets the visibility. The parameter `visibility` of the list only filters.

## Existing Tool Considered

Copier (MIT) renders the template files and a later `copier update` brings them. `curl` (MIT) reads the registry. The change builds no code and deletes no internal code.
