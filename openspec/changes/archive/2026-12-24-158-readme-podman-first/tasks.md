# Tasks

## 1. Open the README with the Podman Features

Kind: documents. Changes: `README.md`.

- [x] 1.1 Write the opening and the paragraph about the fork.
  - Verification: `$ sed -n '3,5p' README.md` prints the two paragraphs
- [x] 1.2 Move "Usage" before the tables, with a complete example.
  - Verification: `$ grep -nE '^## ' README.md` prints `Usage` before `Features`
- [x] 1.3 Move the check of 2026-11-19 and remove the sentences about pull requests.
  - Verification: `$ grep -cE 'pull request|^## Purpose' README.md` prints `0`
