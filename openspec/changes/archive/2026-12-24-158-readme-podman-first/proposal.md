# Proposal: #158

## Why

`README.md` gives its useful point late (#158). Docker does not install on `debian:sid`, and the two Podman Features take its place. The page starts with the counts of a compatibility check instead. Its example has the placeholder `<id>`, and only the last line says that the repository started as a fork.

## What Changes

- The opening names the two Podman Features and says why they exist on `debian:sid`.
- The second paragraph says that the repository started as a fork of `devcontainers/features`, and that the two Podman Features were written for it.
- "Usage" comes before the tables and has a complete `devcontainer.json` with a non-root remote user.
- "Usage" says that `podman-in-podman` runs the dev container in privileged mode, and links to the section Security of the Feature.
- The result of the check of 2026-11-19 moves from "Purpose" to "Upstream Features that work on debian:sid".
- The heading "Purpose" and the two sentences about pull requests go away. `CONTRIBUTING.md` holds the rule for a new row in the Features table.
- The change alters no behavior that a consumer observes, so it has no spec delta and sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. No spec changes.

## Impact

- A reader sees the purpose and an example to copy on the first screen.

## Feasibility

- The codename lists in `install.sh` of `docker-in-docker` and `docker-outside-of-docker` of `devcontainers/features` name neither `forky` nor `sid` (read on 2026-12-24).
- `https://download.docker.com/linux/debian/dists/forky/Release` and the same path for `sid` return 404 (2026-12-24).
- The example has the image, the remote user and the `common-utils` option of the scenario `sid_usable` in `test/_global/scenarios.json`.
- `src/podman-in-podman/devcontainer-feature.json` sets `privileged: true`.

## Existing Tool Considered

`npm run docs` writes the README of each Feature and does not write the README of the collection. The change builds no code and deletes no internal code.
