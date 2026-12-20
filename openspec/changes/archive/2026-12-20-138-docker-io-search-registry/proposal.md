# Proposal: #138

## Why

Issue #138: with `dockerCompat` true, `docker` is Podman, but `/etc/containers/registries.conf` has no `unqualified-search-registries`. `docker run --rm -i grafana/mcp-grafana` fails with `short-name "grafana/mcp-grafana" did not resolve to an alias and no unqualified-search registries are defined`. A Docker CLI resolves a short name against docker.io.

## What Changes

- With `dockerCompat` true, `install.sh` writes the drop-in `/etc/containers/registries.conf.d/50-podman-in-podman.conf` with `unqualified-search-registries = ["docker.io"]`. It writes no file when `dockerCompat` is false or skipped.
- The version of the Feature goes to 1.1.0. NOTES.md and the generated README describe the file.
- The change sets `skip_specs: true`. It fits one pull request.

## Capabilities

None. The change has no spec delta.

## Impact

- A short image name resolves against docker.io in a dev container that sets `dockerCompat`. The file `registries.conf` stays as the user has it.

## Feasibility

On Podman 5.8.10 with the drop-in, `podman info --format '{{index .Registries "search" 0}}'` prints `docker.io`. Without it, the pull of a short name fails with the error above. The scenario `docker_compat` fails before the change and passes after it.

## Existing Tool Considered

The drop-in directory `registries.conf.d` of containers-registries.conf(5) (Apache-2.0) is the standard way to set the search registries. No code is built.
