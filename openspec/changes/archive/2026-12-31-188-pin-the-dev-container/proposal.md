# Proposal: #188

## Why

The dev container names two moving references: an image with no digest, and a Feature with only its major version
(#188). Two persons who create it on different days can get different contents, and no commit shows the change.

## What Changes

- The image has the digest of its manifest list.
- The Feature `podman-in-podman` has its exact version, and `devcontainer-lock.json` holds its digest.
- `.gitignore` left the lock file out, because Renovate could not update it (#19). The Renovate of dan-petty/homelab
  has a task for this file (dan-petty/homelab#367), so the rule goes away.
- `CONTRIBUTING.md` says how Renovate updates the two files.
- No spec delta: the change pins the contents that the dev container has, and a consumer of the Features sees no
  difference.
- Fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.devcontainer/devcontainer.json`, `.devcontainer/devcontainer-lock.json`, `.gitignore`, `CONTRIBUTING.md`.
- Order: the task must cover this repository first (`matchRepositories` in `k8s/renovate/values.yaml` of
  dan-petty/homelab). Before that, an update leaves the lock file at the old version.

## Feasibility

Confirmed on 2026-12-31:

- `skopeo inspect --raw` gives the digest of the manifest list of `javascript-node:5-22`, with an amd64 and an arm64
  image.
- `devcontainer upgrade` 0.93.0 writes the lock file with the digest of `podman-in-podman` 1.1.0.
- Renovate updated `devcontainer.json` and the lock file of dan-petty/dreamscaper in one pull request
  (dan-petty/dreamscaper#170).

## Existing Tool Considered

The lock file is a function of the Dev Containers CLI, which `package-lock.json` pins. The change builds no tool and
deletes no internal code.
