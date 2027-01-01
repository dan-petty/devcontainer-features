# podman-in-podman Specification Delta

## ADDED Requirements

### Requirement: Remove the Podman state of the last start
At each start of the container, `podman-init.sh` SHALL remove the runtime files that Podman and crun keep of the last start, before its first `podman` command. It SHALL keep the logins in `auth.json`, and SHALL NOT remove a folder that is a mount. A later run in the same start SHALL remove nothing.

#### Scenario: A container ran at the last stop
- **WHEN** a nested container ran at the stop of the dev container, and the host has a different boot ID at the next start
- **THEN** `podman info` exits 0 for root and for the remote user, `podman ps` does not show the nested container, `podman start` starts it, and `auth.json` is still there.

#### Scenario: A rootful container has a fixed address
- **WHEN** a rootful container with `--ip` ran at the stop of the dev container
- **THEN** `podman start` starts it again with the same address.

#### Scenario: A second run in the same start
- **WHEN** a nested container runs and `sudo /usr/local/share/podman-init.sh true` runs again
- **THEN** the nested container still runs and answers `podman exec`.
