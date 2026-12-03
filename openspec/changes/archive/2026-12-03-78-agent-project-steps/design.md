# Design

## Decisions

- Copy the template text now. Copier then finds the same text on the next update, so no conflict arises.
- Keep the placeholder line `Product: <one line: ...>` of `openspec/config.yaml`. The file is template-owned, and the next Copier update would overwrite a fact written there.
- The package visibility stays with a person. The REST API of GitHub has no endpoint for it, and the step needs the login of a person at a provider.

## Rejected alternatives

- Wait for the Copier update: the old sentences stay in force until Renovate opens its pull request.
- Make the package public through the REST API: the API has no such endpoint (see Feasibility of the proposal).
