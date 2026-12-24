## MODIFIED Requirements

### Requirement: OpenSpec dev dependency
The root `package.json` MUST list `@fission-ai/openspec` in devDependencies at an exact version.

#### Scenario: The check finds the pin
- **WHEN** `npm pkg get "devDependencies.@fission-ai/openspec"` runs at the root of the branch.
- **THEN** The command prints one full version, such as `1.2.3`, with no range operator such as `^` or `~`.
