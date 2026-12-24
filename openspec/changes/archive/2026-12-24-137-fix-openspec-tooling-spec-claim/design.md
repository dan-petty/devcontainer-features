# Design

## Decisions

- Read the pin from `package.json` with `npm pkg get`. The requirement is about the text of the manifest, and the command prints that text, so a range such as `^2.4.2` shows.
- Keep the purpose of the spec. It names no subcommand, and `devops openspec validate` is an OpenSpec check of the `devops` command that uses the pin.

## Rejected alternatives

- Add `devops openspec check` to devops-cli: dan-petty/devops-cli#8042 removed the command, and devops-cli is another repository.
- `devops openspec validate --all --strict`: it reads no manifest. It starts the `openspec` on `PATH` when `node_modules` has none, so it passes with no pin.
- `npm ls --package-lock-only @fission-ai/openspec`: it prints the resolved version of the lockfile, so a range in `package.json` does not show.
- A `node -p` expression: it gives the same value with a longer command.
