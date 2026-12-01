# Design

## Decisions

- **Set `dockerDashComposeVersion` to `none` in the docker-in-docker entry of both `with_docker_in_docker` scenarios.**: Neither test script uses Docker Compose, so the scenario needs no Compose and no checksum download. The Feature stays, so the test purpose holds.
- **Change both Podman scenario files in one group of kind other, proved by a manual process of two live runs.**: The two edits are one line each and have the same reason. No devops command checks a scenario value and the pod has no container engine, so only the live runs prove the change.
- **Carry no spec delta.**: The files are test scenarios under `test/`. The only capability, `pr-title-scopes`, is about pull request titles, and no test asserts a value of a manifest.

## Rejected alternatives

- **Keep the default value of `dockerDashComposeVersion`.**: The default downloads Compose and its checksum. `test/podman-in-podman/scenarios.json` shows the entry sets only `moby`, so the transient failure stays.
- **Patch or wrap the install script of the upstream Feature.**: Probe line: The path `src/docker-in-docker/install.sh` is no file at the root of the staging commit. The repository does not own the script, and a patch adds code to keep.
- **Remove the docker-in-docker Feature from the two scenarios.**: `test/podman-in-podman/with_docker_in_docker.sh` checks `server_is_dockerd` and `docker run`, which need the dockerd of the Feature, so removal changes the purpose.
- **Verify with a `devops ci test` call on the scenarios.json path.**: No `devops` command in the inputs reads a scenarios.json value, and a test of a manifest value is not allowed. Only the live run proves the build.

## Security

Network downloads of Docker Compose and its checksum stop in these two test scenarios, so less data crosses the trust boundary. No credential or egress rule changes. A person confirms the live runs of both scenarios pass. The live check fails if the Feature rejects the value none.
