#!/bin/bash
# dockerCompat as vscode. The health-check daemon is on PATH and runs once for each
# Podman store. A second entrypoint run starts no duplicate. A compose service with a 2 s
# health check becomes healthy, so a service that depends on it starts and up exits.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "podman-check" /usr/local/share/podman-check.sh

daemon_count() { # UID
    local uid="$1" dir cmdline count=0
    for dir in /proc/[0-9]*; do
        if [ "$(stat -c %u "$dir" 2> /dev/null)" != "$uid" ]; then
            continue
        fi
        cmdline=$(tr '\0' ' ' 2> /dev/null < "$dir/cmdline") || continue
        case "$cmdline" in
            "/usr/local/bin/podman-healthcheckd "*) count=$((count + 1)) ;;
        esac
    done
    echo "$count"
}
wait_for_daemons() {
    local tries=0
    until [ "$(daemon_count 0)" = 1 ] && [ "$(daemon_count "$(id -u)")" = 1 ]; do
        tries=$((tries + 1))
        if [ "$tries" -ge 40 ]; then
            return 1
        fi
        sleep 0.25
    done
}
one_daemon_for() { [ "$(daemon_count "$1")" = 1 ]; }
same_counts() {
    [ "$(daemon_count 0)" = 1 ] && [ "$(daemon_count "$(id -u)")" = 1 ]
}

check "daemon on PATH" command -v podman-healthcheckd
wait_for_daemons || echo "daemons did not start"
check "daemon runs for root" one_daemon_for 0
check "daemon runs for the remote user" one_daemon_for "$(id -u)"
check "second run with sudo" sudo /usr/local/share/podman-init.sh true
sleep 1
check "no duplicate daemon" same_counts

# After a restart of the container, the PID file of the user can hold the PID of the root daemon.
# The entrypoint can also start in a folder that the user cannot enter, and through sudo, which
# gives a PATH with no /usr/local/bin on Debian sid.
pid_file=/run/podman-in-podman/healthcheck-$(id -un).pid
restart_with_the_pid_of_the_other_daemon() {
    local tries=0
    kill "$(cat "$pid_file")"
    until [ "$(daemon_count "$(id -u)")" = 0 ]; do
        tries=$((tries + 1))
        if [ "$tries" -ge 40 ]; then
            return 1
        fi
        sleep 0.25
    done
    sudo cp /run/podman-in-podman/healthcheck-root.pid "$pid_file"
    sudo sh -c 'cd /root && /usr/local/share/podman-init.sh true'
    wait_for_daemons
}
daemon_runs_in_root_folder() { [ "$(readlink "/proc/$(cat "$pid_file")/cwd")" = / ]; }
check "a stale PID and the PATH of sudo do not stop the daemon" restart_with_the_pid_of_the_other_daemon
check "daemon runs in /" daemon_runs_in_root_folder

# The directory name is the compose project name.
project="$(mktemp -d)/pinp"
mkdir "$project"
cat > "$project/compose.yaml" << 'COMPOSE'
services:
  a:
    image: quay.io/libpod/alpine:latest
    init: true
    command: sleep 600
    healthcheck:
      test: ["CMD", "true"]
      interval: 2s
      timeout: 1s
      retries: 3
  b:
    image: quay.io/libpod/alpine:latest
    init: true
    command: sleep 600
    depends_on:
      a:
        condition: service_healthy
COMPOSE
cd "$project"

# podman-compose of debian:trixie and ubuntu:noble has no option --wait. The one of ubuntu:noble
# also starts b before a is healthy. So the test gives --wait only to a podman-compose that has
# it, and the checks below look at the containers.
up=(docker compose up -d)
if podman-compose up --help | grep -q -- '--wait'; then
    up+=(--wait)
fi
echo "command: ${up[*]}"
check "compose starts the dependent service" timeout 60 "${up[@]}"

services() { podman ps -a --format '{{.Names}} {{.Status}}'; }
in_30_seconds() { # COMMAND
    local tries=0
    until "$@"; do
        tries=$((tries + 1))
        if [ "$tries" -ge 30 ]; then
            services
            return 1
        fi
        sleep 1
    done
}
a_is_healthy() { services | grep -E '^pinp[-_]a([-_]| ).*\(healthy\)'; }
b_is_running() { services | grep -E '^pinp[-_]b([-_]| ).*(Up|running)'; }
check "a is healthy" in_30_seconds a_is_healthy
check "b runs" in_30_seconds b_is_running

reportResults
