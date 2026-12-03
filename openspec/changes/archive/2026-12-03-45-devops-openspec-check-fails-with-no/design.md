# Design

## Decisions

- **Pin `@fission-ai/openspec` at an exact version, with no range.**: Both existing devDependencies of `package.json` use exact versions, and Renovate updates them.
- **Write the lockfile entry with `npm install --package-lock-only --ignore-scripts`, not by hand.**: The entry holds a resolved URL and an integrity hash that only npm can compute from the registry. The finding of the check names this command.
- **Make no change to `.github/renovate.json`.**: The file extends the shared preset, and `CONTRIBUTING.md` says Renovate updates `package.json` and `package-lock.json`.
- **Name the new pin in the `Dependencies` section of `CONTRIBUTING.md`.**: That section lists the packages that Renovate updates, so the new pin must be there too.

## Rejected alternatives

- **Use a caret range for `@fission-ai/openspec`.**: `package.json` holds `"semver": "7.8.6"` and `"@devcontainers/cli": "0.91.0"`: no devDependency uses a range.
- **Edit `package-lock.json` by hand to add the entry.**: The lockfile entries hold an `integrity` field such as `sha512-9lpSSU4Mly3mrtruwLs1eLK6+gzbzqeBFwRNjIjE+9LuDpWdYctrQlQ3ej1Ilgi7gknpsTRnPoLP8DpCHqHIJw==` that a person cannot derive without the registry.
- **Relax the check in `devops openspec check` so it accepts no pin.**: The finding says no version writes the skills, so the pin is the real fault, and rule 10 of `AGENTS.md` asks to fix the cause.
