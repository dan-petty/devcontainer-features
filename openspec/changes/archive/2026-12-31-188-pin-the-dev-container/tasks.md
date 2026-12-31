# Tasks

## 1. Pin the dev container

Kind: configuration. Changes: `.devcontainer/devcontainer.json`, `.devcontainer/devcontainer-lock.json`,
`.gitignore`, `CONTRIBUTING.md`.

- [x] 1.1 Add the digest of the image and the exact version of the Feature.
  - Verification: `$ devcontainer read-configuration --workspace-folder .`
- [x] 1.2 Write the lock file, stop ignoring it, and say in `CONTRIBUTING.md` how Renovate updates it.
  - Verification: `$ devcontainer upgrade --workspace-folder . --dry-run`
