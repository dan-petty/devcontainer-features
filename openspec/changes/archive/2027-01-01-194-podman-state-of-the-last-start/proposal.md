# Proposal: #194

## Why

Issue #194: each start of the dev container is a boot for the Podman in it, but `/run` keeps the files of the last start. After a restart, Podman shows a dead container as `Up` and does not start it. After a reboot of the host, each `podman` command exits 125 with `an unhandled reboot has occurred`.

## What Changes

- `src/podman-in-podman/podman-init.sh` removes the runtime files of Podman and crun once for each start of the container, before the first `podman` command. It keeps the logins in `auth.json` and does not touch a folder that is a mount.
- `test/podman-in-podman/scenarios.json` gains the scenario `restart`, and `test/podman-in-podman/restart.sh` checks a container of the last start, a rootful container with a fixed address, the changed boot ID, the logins and a second run of the entrypoint.
- `src/podman-in-podman/NOTES.md` names the new step and says that no container starts again by itself. `npm run docs` writes `README.md`.
- The Feature version goes from 1.2.0 to 1.2.1.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `podman-in-podman`: gains the requirement to remove the state of the last start.

## Impact

- A dev container with the Feature works after a restart and after a reboot of the host, with its containers, images and volumes.
- An existing dev container gets the fix when it is built again with version 1.2.1.

## Feasibility

**Premise verdict:** holds. On 2027-01-01, both faults occurred with the entrypoint of version 1.2.0 and Podman 5.8.10, and did not occur with the changed entrypoint. The outer container stopped and started in both runs.

## Existing Tool Considered

Podman has no command for this. Its error text tells the user to delete the folders, and `podman system migrate` stops with the same error. A tmpfs on `/run` would hide the files that the image and other Features have there.

Internal code deleted: none.
