#!/bin/bash
# Default options as vscode. The files in /run stay after a stop and a start of the dev
# container, and after a reboot of the host. The entrypoint removes the old state of Podman
# once for each start. So a container of the last start does not show as running and starts
# again, and a run of the entrypoint in the same start does not touch a running container.
# Under Docker, rootful Podman keeps its addresses in /run/containers/networks, and under
# rootless Podman in /run/containers/storage/networks. So a rootful container has a fixed
# address, which Podman must give to it again.
set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "podman-check" /usr/local/share/podman-check.sh

user_run=/run/user/$(id -u)
started=/run/podman-in-podman/started
runs() { [ "$(podman ps --filter name=keep --format '{{.Names}}')" = keep ]; }
does_not_run() { ! runs; }
answers() { podman exec keep true; }
fixed_address_answers() { sudo podman exec fixed ip address show | grep -F 192.0.2.50/; }

check "start a container" podman run -d --name keep quay.io/libpod/alpine:latest sleep 600
echo '{}' > "$user_run/containers/auth.json"
check "make a rootful network" sudo podman network create --subnet 192.0.2.0/24 fixed
# Some rootless hosts give no cgroup to a nested rootful container.
check "start a rootful container with a fixed address" sudo podman run -d --name fixed \
    --cgroups=disabled --network fixed --ip 192.0.2.50 quay.io/libpod/alpine:latest sleep 600
check "second run in the same start" sudo /usr/local/share/podman-init.sh true
check "the container still answers" answers
check "the rootful container still answers" fixed_address_answers

# A test cannot stop its own container. So end each process of the nested containers with no
# chance to write its state, as a stop of the dev container does. Then give the files the
# values of an earlier start and of an earlier boot of the host.
end_processes() {
    local pids
    pids="$(podman inspect --format '{{.State.ConmonPid}} {{.State.Pid}}' keep)
        $(sudo podman inspect --format '{{.State.ConmonPid}} {{.State.Pid}}' fixed)"
    # The name server of the rootful network, where Podman starts one.
    sudo pkill -KILL -x aardvark-dns || true
    # shellcheck disable=SC2086 # Two process IDs of each container.
    sudo kill -KILL $pids "$(cat "$user_run/libpod/tmp/pause.pid")"
}
an_earlier_start() {
    local boot=00000000-0000-0000-0000-000000000000
    sudo sh -c "echo '$boot 1' > $started && echo $boot > /run/libpod/alive && echo $boot > $user_run/libpod/tmp/alive"
}
check "end the processes of the containers" end_processes
check "state files of an earlier start" an_earlier_start

check "run the entrypoint" sudo /usr/local/share/podman-init.sh true
check "podman-check after the start" /usr/local/share/podman-check.sh
check "rootful Podman after the start" sudo podman info --format '{{.Store.RunRoot}}'
check "the container does not show as running" does_not_run
check "the container starts again" podman start keep
check "the container shows as running" runs
check "the container answers" answers
check "the rootful container starts again" sudo podman start fixed
check "the rootful container has its address" fixed_address_answers
check "the logins stay" test -f "$user_run/containers/auth.json"

reportResults
