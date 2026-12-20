# Proposal: #140

## Why

Issue #140: the Feature `podman-outside-podman` installs `podman-docker` when `dockerCompat` is true, so `docker` runs Podman. The container then has no `unqualified-search-registries`, and a short image name fails: `docker run --rm -i grafana/mcp-grafana` ends with `short-name "grafana/mcp-grafana" did not resolve to an alias and no unqualified-search registries are defined`. A Docker CLI resolves a short name against docker.io. Pull request #139 (closed as merged) writes the drop-in for `podman-in-podman`; this Feature still writes none.

## What Changes

- With `dockerCompat` true, `src/podman-outside-podman/install.sh` writes the drop-in `/etc/containers/registries.conf.d/50-podman-outside-podman.conf` with `unqualified-search-registries = ["docker.io"]`. With `dockerCompat` false, or skipped because another Feature or package owns the `docker` command, it writes no file. `/etc/containers/registries.conf` stays as it is.
- The version of the Feature goes from 1.0.0 to 1.1.0. The description of the `dockerCompat` option in `devcontainer-feature.json` and the section `## Docker compatibility` of `NOTES.md` name the search registry, and `npm run docs` writes the README from them.
- The scenario `docker_compat` of `test/podman-outside-podman/` checks the drop-in, and the scenario `minimal` checks that it is absent.
- No new option. The change fits one pull request.

## Capabilities

### New Capabilities
- `podman-outside-podman`: the search registry that the Feature writes when `dockerCompat` is true, and the docker.io resolution of a short image name that the drop-in gives.

### Modified Capabilities

None. No capability of `openspec/specs/` covers a Feature of `src/`.

## Impact

- A container built with the Feature and `dockerCompat: true` resolves a short image name against docker.io. A container built without `dockerCompat` is unchanged.
- `test/podman-outside-podman/docker_compat.sh` and `test/podman-outside-podman/minimal.sh` gain one check each. `scripts/podman-common.sh` stays untouched, so the two copies remain equal for the `cmp` of `lint.yaml`.
- The version 1.1.0 is new, so `release.yaml` publishes it after the merge.

## Feasibility

**Premise verdict:** holds

- The premise is in the tree at HEAD. `src/podman-outside-podman/install.sh` writes `/etc/containers/nodocker` through `podman_common_install_podman_docker` and writes no file under `/etc/containers/registries.conf.d`, while `src/podman-in-podman/install.sh` writes `50-podman-in-podman.conf` there since pull request #139 (closed as merged).
- `/etc/containers/registries.conf:21` of this host (Podman 5.8.10) holds the commented line `# unqualified-search-registries = ["example.com"]`: with no drop-in, the file defines no search registry, which is the failure that issue #140 reports.
- The mechanism is documented by the man page `containers-registries.conf.d(5)` of Podman 5.8.10 on this host: `zcat /usr/share/man/man5/containers-registries.conf.d.5.gz` states that the files of `/etc/containers/registries.conf.d` load in alphanumerical order after `/etc/containers/registries.conf`, and that a drop-in that sets `unqualified-search-registries` overwrites the value of the main file.
- The scenario tests need a container engine and the Podman API socket of a host, so the runs of `npx devcontainer features test -f podman-outside-podman` are tasks of the pull request; this planning sandbox allows no user namespace (`unshare -Ur true` prints `unshare failed: Operation not permitted`), so no scenario ran here.

Sample source: `podman info --format '{{index .Registries "search" 0}}'` and `docker pull grafana/mcp-grafana` in a container built with this Feature and `dockerCompat: true`; the format of the drop-in is documented at https://github.com/containers/image/blob/main/docs/containers-registries.conf.5.md

## Existing Tool Considered

The alternatives check of 2026-12-20 in issue #140 records `Tool: none found`. Podman reads the directory `/etc/containers/registries.conf.d` itself, so the change builds nothing: it adds about 8 lines to `install.sh` and 2 test checks. The cost to build is about 1,500 tokens, the cost to keep and fix about 200 tokens per year, and about 10 minutes of elapsed work.

Internal code deleted: none.
