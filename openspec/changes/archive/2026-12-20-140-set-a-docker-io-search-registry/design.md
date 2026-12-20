# Design

## The drop-in

`install.sh` writes the file `/etc/containers/registries.conf.d/50-${FEATURE_ID}.conf`, which is `/etc/containers/registries.conf.d/50-podman-outside-podman.conf` for `FEATURE_ID=podman-outside-podman`, inside the branch that installs `podman-docker`. A second install writes the same content. The content is the pair of lines that `src/podman-in-podman/install.sh:72-76` writes since pull request #139 (closed as merged):

```ini
# Written by the podman-outside-podman Feature (dockerCompat).
unqualified-search-registries = ["docker.io"]
```

The `50-` prefix keeps the position in the load order that `podman-in-podman` uses. The man page `containers-registries.conf.d(5)` of Podman 5.8.10 (`zcat /usr/share/man/man5/containers-registries.conf.d.5.gz`) states that only files with the `.conf` suffix load, in alphanumerical order, and that a drop-in that sets `unqualified-search-registries` overwrites the value of `/etc/containers/registries.conf`. So the drop-in gives the registry without an edit of the main file. `podman_common_install_podman_docker` in `scripts/podman-common.sh` makes only `/etc/containers`, so `install.sh` makes `/etc/containers/registries.conf.d` with `mkdir -p`.

The file is written in the same branch as `podman_common_install_podman_docker`, so a `dockerCompat` that `podman_common_skip_docker_compat` skips writes no drop-in either. The `docker` command of `docker-in-docker` then keeps the registry config of the container as it is.

## The test

The scenario `docker_compat` greps the file and the scenario `minimal` tests that it does not exist, as the scenarios of `podman-in-podman` do. The pull of a short image name needs the network to docker.io and the engine of a host, so it is the live check of the item and no scenario test.

## Alternatives

- **Write the registry into `/etc/containers/registries.conf`.** Rejected: the issue asks for no change to that file, and the file belongs to the package `podman` and to the user. The man page `containers-registries.conf.d(5)` shows that a drop-in sets the same field without an edit of the main file.
- **Add the writer to `scripts/podman-common.sh` and call it from both Features.** Rejected: `lint.yaml` compares the two copies of the file with `cmp`, so the change would also edit `src/podman-in-podman/install.sh` and the `podman-in-podman` Features' tests, which issue #140 does not cover. One `cat` in `install.sh` keeps the change to the one Feature.
- **Check the resolved search registry with `podman info --format '{{index .Registries "search" 0}}'` in the scenario, as the scenario `docker_compat` of `podman-in-podman` does.** Rejected: `podman` in this Feature is a link to `podman-remote`, so `podman info` reports the info of the host engine, as `test/podman-outside-podman/test.sh:19` asserts with `{{.Host.ServiceIsRemote}}`. The `Registries` field of that reply is the config of the host, for example of the CI runner, not the drop-in of the container, so the check would prove nothing about this Feature and would fail on a host whose config differs.
- **Pull a short image name in a scenario test.** Rejected: the pull needs the network to docker.io and takes an image whose content the test does not own, so a network failure would show as a failure of the Feature. The live check after the release runs the pull once, by hand.
