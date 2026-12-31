# Design

## Context

`podman-init.sh` already starts one detached process for the rootful Podman API service with `setsid -f`, a PID file and a check that the PID is a live process of the expected command. `install.sh` installs packages from the Debian archive and writes the Feature files under `/usr/local/share/`. `podman-healthcheckd` has no Debian package: its upstream releases provide an x86_64 tarball with a binary and a separate SHA-256 file, under an asset name that holds no version.

## Goals / Non-Goals

**Goals:**

- Containers of both Podman stores get health results on the interval of their health check, without a manual `podman healthcheck run` and without systemd.
- The entrypoint keeps its rule that a second run changes nothing.
- The scenario `healthcheck` fails on the tree before this change, and passes after it.

**Non-Goals:**

- No supervisor: a daemon that crashes is started again at the next container start, not sooner.
- No architecture other than x86_64; the repository tests only linux/amd64.
- `podman-check.sh` does not check the daemon; the scenario checks the processes.

## Decisions

- **Install the upstream release binary, not the `.deb`.** The `.deb` of podman-healthcheckd is built with `cargo-deb` and can carry a systemd unit; the tarball holds only the binary, which is what a container without systemd needs. The install uses the versionless URL `https://github.com/franzos/podman-healthcheckd/releases/latest/download/podman-healthcheckd-x86_64-unknown-linux-gnu.tar.gz` and its `.sha256` companion, verifies the tarball with `sha256sum -c`, and installs the binary with `install -m 0755 ... /usr/local/bin/podman-healthcheckd`. This writes no version pin and follows the rule of `CONTRIBUTING.md` against version pins. It adds `curl` to the packages installed from the Debian archive. On an architecture other than x86_64, and when `ldd` finds that the glibc of the image is too old for the binary, the install prints a warning, installs no daemon and goes on, because Podman works without it.
- **Start one daemon per store as that store's user.** The daemon runs `podman` from its own environment, so the store it watches is the store of the user that runs it. The rootful daemon runs as root. The rootless daemon runs through `runuser -u "$user" -- env HOME="$home" XDG_RUNTIME_DIR="$run_dir" ...`, as the rootless `podman system migrate` call already does. The folder `/run/podman-in-podman/` belongs to root, so root makes the PID file of the rootless daemon first, with the remote user as its owner. Each daemon starts with `setsid -f` and writes its PID with `echo $$ > "$1" && exec podman-healthcheckd` before the exec; each has a log in `/run/podman-in-podman/` (`healthcheck-root.log`, `healthcheck-<user>.log`) and a PID file (`healthcheck-root.pid`, `healthcheck-<user>.pid`).
- **Keep the start idempotent with a cmdline check.** A function in `podman-init.sh` mirrors `service_runs`: it reads the PID file, rejects an empty or non-numeric value, reads `/proc/<pid>/cmdline`, and treats the daemon as running only when the cmdline is `podman-healthcheckd`. A second entrypoint run then starts no second daemon, and a stale PID file of a stopped container does not prevent a start even when the PID belongs to another process. The two daemons have the same command line, so the function also compares the owner of the process. The entrypoint starts the daemon by its full path: on a rootless Podman host the setup runs through `sudo`, and the `PATH` that `sudo` gives on Debian sid does not hold `/usr/local/bin`. Only the root daemon starts when the remote user is root.
- **Test the real failure in the `healthcheck` scenario.** The scenario sets `dockerCompat: true`, as the issue reproduction does. Service `a` has `healthcheck: {test: ["CMD", "true"], interval: 2s, timeout: 1s, retries: 3}` and service `b` has `depends_on: {a: {condition: service_healthy}}`. The issue shows that `docker compose up` with this file hangs without the daemon. `timeout 60 docker compose up -d` exits 0 after the change. `podman-compose` 1.0.6 of ubuntu:noble and 1.3.0 of debian:trixie have no option `--wait`, and 1.0.6 does not wait for `service_healthy`, so the test gives `--wait` only where the option exists, and it reads the state of the two containers on each image. The test uses `podman-check.sh` before it reads the processes, so the entrypoint has written its `ready` marker and the daemons have started.
- **Document the scheduler and its limit.** `NOTES.md` states that Podman uses systemd timers, that the container has no systemd, and that the Feature runs `podman-healthcheckd` for both stores at container start. It names `docker compose up` with `condition: service_healthy` and `docker compose up --wait` as the commands that hang without it, and states that no supervisor restarts a daemon after a crash. The section `## Start of the container` gains the daemon step and the runtime files list gains the logs and PID files.

## Rejected alternatives

- **Start only one daemon as root.** Rejected: the daemon invokes `podman` from its own environment, so a root daemon watches only the rootful store; health checks of the remote user's rootless containers would still never run.
- **Download a pinned release version.** Rejected: `CONTRIBUTING.md` forbids a version pin in `install.sh`. The versionless `latest/download` asset URL and the published checksum give a current verified binary without a pin.
- **Require the user to start the daemon or use `podman healthcheck run` by hand.** Rejected: `docker compose up` with `service_healthy` and `docker compose up --wait` would still hang by default, and the issue expects the two commands to work.
- **Add a supervisor with a restart loop.** Rejected: it adds a process manager and image dependency for a failure that the next container start already repairs. The entrypoint starts the daemons at each start, as it does for the API service, and `NOTES.md` states the limit.

## Risks / Trade-offs

- [The image build needs GitHub Releases and a newer upstream asset name change breaks the download] -> The install fails loudly on a missing download or a checksum mismatch, and the scenario fails; the URL is one line to update. The asset names have held since v0.1.2 through v0.1.4.
- [Two daemons can start when two entrypoint runs overlap] -> Both check the PID file before `setsid -f`; overlapping starts of the entrypoint do not occur in the container start path, and a duplicate daemon only runs the idempotent `podman healthcheck run`.
- [The daemon does not handle `start_period` or events before its start] -> It enumerates running containers at startup and its source waits for the `start_period` before the first check; the scenario starts containers after the daemons, and the test waits for the health interval.

## Open Questions

None.
